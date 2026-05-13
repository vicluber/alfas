<?php

namespace App\Services\Revenue;

use App\Models\Agency;
use App\Models\Invoice;
use App\Models\Person;

/**
 * Holds all data points that can be resolved from an invoice and its related entities.
 * Built once per invoice, then passed to the ReceiverResolver for each rule.
 *
 * Null values mean the data is not available for this invoice — the resolver
 * will throw if a rule requires a field that is null.
 */
class InvoiceContext
{
    public function __construct(
        public readonly int     $platformPersonId,
        public readonly ?int    $agencyOwnerId,
        public readonly ?int    $hostPersonId,
        public readonly ?int    $sellerPersonId,
        public readonly ?int    $buyerPersonId,
        public readonly ?int    $alfaModuleId,
        public readonly ?int    $clientCityId,
        public readonly ?int    $planCityId,
        public readonly ?int    $productCityId,
    ) {}

    public static function fromInvoice(Invoice $invoice): self
    {
        $invoice->loadMissing([
            'buyer',
            'originPlan.invoice',
            'originPlan.city',
            'plan.city',
            'purchases.product.business',
        ]);

        return new self(
            platformPersonId: self::resolvePlatformPersonId(),
            agencyOwnerId:    self::resolveAgencyOwner($invoice),
            hostPersonId:     self::resolveHostPersonId($invoice),
            sellerPersonId:   self::resolveSellerPersonId($invoice),
            buyerPersonId:    $invoice->buyer_person_id,
            alfaModuleId:     self::resolveAlfaModuleId($invoice),
            clientCityId:     self::resolveClientCityId($invoice),
            planCityId:       self::resolvePlanCityId($invoice),
            productCityId:    self::resolveProductCityId($invoice),
        );
    }

    // -------------------------------------------------------------------------

    private static function resolvePlatformPersonId(): int
    {
        $configured = (int) config('app.platform_person_id', 0);
        if ($configured > 0) {
            return $configured;
        }

        return Person::whereHas('user', fn($q) => $q->where('role', 'admin'))
            ->orderBy('id')
            ->value('id') ?? 1;
    }

    private static function resolveAgencyOwner(Invoice $invoice): ?int
    {
        // Direct: invoice carries agency_id (agency_plan_sale, host_plan_sale)
        if ($invoice->agency_id) {
            return Agency::find($invoice->agency_id)?->owner_id;
        }

        // Indirect: marketplace invoice → origin plan → plan's purchase invoice → agency_id
        $originPlanInvoice = $invoice->originPlan?->invoice;
        if ($originPlanInvoice?->agency_id) {
            return Agency::find($originPlanInvoice->agency_id)?->owner_id;
        }

        return null;
    }

    private static function resolveHostPersonId(Invoice $invoice): ?int
    {
        // For host_plan_sale: the buyer of this invoice IS the host
        if ($invoice->invoice_type === 'host_plan_sale') {
            return $invoice->buyer_person_id;
        }

        // For host_marketplace_product_purchase: trace back to the host_plan_sale invoice
        $originPlanInvoice = $invoice->originPlan?->invoice;
        if ($originPlanInvoice?->invoice_type === 'host_plan_sale') {
            return $originPlanInvoice->buyer_person_id;
        }

        return null;
    }

    private static function resolveAlfaModuleId(Invoice $invoice): ?int
    {
        $plan = $invoice->originPlan ?? $invoice->plan;
        if ($plan?->alfa_module_id) {
            return $plan->alfa_module_id;
        }

        $purchase = $invoice->purchases->first();
        if ($purchase?->product) {
            return $purchase->product->alfa_module_id
                ?? $purchase->product->business?->alfa_module_id;
        }

        return null;
    }

    private static function resolveClientCityId(Invoice $invoice): ?int
    {
        if ($invoice->buyer?->city_id) {
            return $invoice->buyer->city_id;
        }

        // Agency plan sales may store a temporary city for the invited client
        if ($invoice->originPlan?->temp_city_id) {
            return $invoice->originPlan->temp_city_id;
        }

        return null;
    }

    private static function resolvePlanCityId(Invoice $invoice): ?int
    {
        // originPlan: the plan linked to a marketplace invoice via plan_id field
        // plan: the plan created FROM a plan purchase invoice (via plans.invoice_id)
        $plan = $invoice->originPlan ?? $invoice->plan;
        return $plan?->city_id;
    }

    private static function resolveProductCityId(Invoice $invoice): ?int
    {
        return $invoice->purchases->first()?->product?->business?->city_id;
    }

    private static function resolveSellerPersonId(Invoice $invoice): ?int
    {
        // For marketplace invoices, invoice.seller_person_id is the expired plan holder
        // (set from market_products.user_id at purchase time) — not the business owner.
        // Resolve the product's actual business_user person instead.
        $marketplaceTypes = [
            'marketplace_product_purchase',
            'platform_marketplace_sale',
            'host_marketplace_product_purchase',
            'admin_invitation_marketplace_product_purchase',
        ];

        if (in_array($invoice->invoice_type, $marketplaceTypes, true)) {
            $business = $invoice->purchases->first()?->product?->business;
            if ($business) {
                return Person::where('business_id', $business->id)
                    ->whereHas('user', fn($q) => $q->where('role', 'business_user'))
                    ->value('id');
            }
            return null;
        }

        return $invoice->seller_person_id;
    }
}
