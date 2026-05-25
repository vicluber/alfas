<?php

namespace App\Services\Revenue;

use App\Models\RevenueDistributionRule;

/**
 * Resolves which person IDs should receive money for a given rule and invoice context.
 *
 * Returns an array of person IDs:
 * - Multiple IDs = split the percentage equally among them (geographic rules)
 * - Empty array  = no receivers found; caller redirects to platform
 *
 * Throws when a rule requires data that is missing from the context — that means
 * either the rule is misconfigured or the invoice was created without required data.
 */
class ReceiverResolver
{
    public function __construct(
        private readonly GeographicLookup $geo,
    ) {}

    public function resolve(RevenueDistributionRule $rule, InvoiceContext $context): array
    {
        return match ($rule->receiver_role) {
            'platform' => [$context->platformPersonId],
            'agent'    => $this->resolveAgent($rule, $context),
            'business' => $this->resolveBusiness($rule, $context),
            'host'     => $this->resolveHost($rule, $context),
            default    => throw new \Exception("Unknown receiver_role '{$rule->receiver_role}' on rule {$rule->id}"),
        };
    }

    // -------------------------------------------------------------------------

    private function resolveAgent(RevenueDistributionRule $rule, InvoiceContext $context): array
    {
        if ($rule->location_context === null) {
            if ($context->agencyOwnerId === null) {
                throw new \Exception("Rule {$rule->id} requires a direct agent but no agency owner could be resolved for this invoice");
            }
            return [$context->agencyOwnerId];
        }

        $neighborhoodId = $this->requireNeighborhoodId($rule, $context);
        return $this->geo->agenciesInZone($neighborhoodId, $context->alfaModuleId);
    }

    private function resolveBusiness(RevenueDistributionRule $rule, InvoiceContext $context): array
    {
        if ($rule->location_context === null) {
            if ($context->sellerPersonId === null) {
                throw new \Exception("Rule {$rule->id} requires a direct business but invoice has no seller_person_id");
            }
            return [$context->sellerPersonId];
        }

        $neighborhoodId = $this->requireNeighborhoodId($rule, $context);
        return $this->geo->businessesInZone($neighborhoodId, $context->alfaModuleId);
    }

    private function resolveHost(RevenueDistributionRule $rule, InvoiceContext $context): array
    {
        if ($rule->location_context === null) {
            if ($context->hostPersonId === null) {
                throw new \Exception("Rule {$rule->id} requires a direct host but no host could be resolved for this invoice");
            }
            return [$context->hostPersonId];
        }

        $neighborhoodId = $this->requireNeighborhoodId($rule, $context);
        return $this->geo->hostsInZone($neighborhoodId, $context->alfaModuleId);
    }

    private function requireNeighborhoodId(RevenueDistributionRule $rule, InvoiceContext $context): int
    {
        $neighborhoodId = match ($rule->location_context) {
            'client_location'  => $context->clientNeighborhoodId,
            'plan_location'    => $context->planNeighborhoodId,
            'product_location' => $context->productNeighborhoodId,
            default            => throw new \Exception("Unknown location_context '{$rule->location_context}' on rule {$rule->id}"),
        };

        if ($neighborhoodId === null) {
            throw new \Exception("Rule {$rule->id} requires location_context '{$rule->location_context}' but the invoice has no neighborhood data for it");
        }

        return $neighborhoodId;
    }
}
