<?php

namespace App\Http\Controllers;

use App\Http\Controllers\Controller;
use App\Models\RevenueDistributionRule;
use App\Models\AlfaModule;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

class RevenueDistributionRuleController extends Controller
{
    public function index()
    {
        $rules = RevenueDistributionRule::with('alfaModule')->orderBy('invoice_type')->orderBy('alfa_module_id')->get();
        return response()->json(['data' => $rules]);
    }

    public function store(Request $request)
    {
        $validatedData = $request->validate([
            'invoice_type' => ['required', 'string', Rule::in(['direct_plan_purchase', 'local_product_purchase', 'agency_plan_sale', 'marketplace_product_purchase', 'host_plan_invitation'])],
            'alfa_module_id' => ['required', 'exists:alfa_modules,id'],
            'receiver_role' => ['required', 'string', Rule::in(['platform', 'business', 'agent', 'reseller', 'host'])],
            'location_context' => ['nullable', 'string', Rule::in(['client_location', 'plan_location', 'product_location'])],
            'geographic_scope' => ['nullable', 'string', Rule::in(['neighborhood', 'city', 'state', 'country'])],
            'percentage' => ['required', 'numeric', 'min:0', 'max:100'],
            'amount_source' => ['required', 'string', Rule::in(['total_paid', 'business_expected_price', 'platform_markup_amount', 'subtotal', 'tax_amount', 'business_discount_amount', 'original_price'])],
        ]);

        // Set defaults

        // Validate that percentages don't exceed 100% for the same invoice_type + alfa_module_id + amount_source combination
        $existingTotal = RevenueDistributionRule::where('invoice_type', $validatedData['invoice_type'])
            ->where('alfa_module_id', $validatedData['alfa_module_id'])
            ->where('amount_source', $validatedData['amount_source'])
            ->sum('percentage');

        if ($existingTotal + $validatedData['percentage'] > 100) {
            return response()->json([
                'message' => 'La suma de porcentajes para este tipo de factura y módulo excedería el 100%.',
                'errors' => ['percentage' => ['La suma total sería ' . ($existingTotal + $validatedData['percentage']) . '%']]
            ], 422);
        }

        $rule = RevenueDistributionRule::create($validatedData);
        return response()->json(['data' => $rule->load('alfaModule')], 201);
    }

    public function show($id)
    {
        $rule = RevenueDistributionRule::with('alfaModule')->findOrFail($id);
        return response()->json(['data' => $rule]);
    }

    public function update(Request $request, $id)
    {
        $rule = RevenueDistributionRule::findOrFail($id);

        $validatedData = $request->validate([
            'invoice_type' => ['required', 'string', Rule::in(['direct_plan_purchase', 'local_product_purchase', 'agency_plan_sale', 'marketplace_product_purchase', 'host_plan_invitation'])],
            'alfa_module_id' => ['required', 'exists:alfa_modules,id'],
            'receiver_role' => ['required', 'string', Rule::in(['platform', 'business', 'agent', 'reseller', 'host'])],
            'location_context' => ['nullable', 'string', Rule::in(['client_location', 'plan_location', 'product_location'])],
            'geographic_scope' => ['nullable', 'string', Rule::in(['neighborhood', 'city', 'state', 'country'])],
            'percentage' => ['required', 'numeric', 'min:0', 'max:100'],
            'amount_source' => ['required', 'string', Rule::in(['total_paid', 'business_expected_price', 'platform_markup_amount', 'subtotal', 'tax_amount', 'business_discount_amount', 'original_price'])],
        ]);

        // Set defaults

        // Validate percentages (excluding current rule)
        $existingTotal = RevenueDistributionRule::where('invoice_type', $validatedData['invoice_type'])
            ->where('alfa_module_id', $validatedData['alfa_module_id'])
            ->where('amount_source', $validatedData['amount_source'])
            ->where('id', '!=', $id)
            ->sum('percentage');

        if ($existingTotal + $validatedData['percentage'] > 100) {
            return response()->json([
                'message' => 'La suma de porcentajes para este tipo de factura y módulo excedería el 100%.',
                'errors' => ['percentage' => ['La suma total sería ' . ($existingTotal + $validatedData['percentage']) . '%']]
            ], 422);
        }

        $rule->update($validatedData);
        return response()->json(['data' => $rule->load('alfaModule')]);
    }

    public function destroy($id)
    {
        $rule = RevenueDistributionRule::findOrFail($id);
        $rule->delete();
        return response()->json(['message' => 'Revenue distribution rule deleted successfully']);
    }

    // Additional helper endpoints
    public function getOptions()
    {
        $alfaModules = AlfaModule::all(['id', 'name']);

        return response()->json([
            'data' => [
                'invoice_types' => [
                    ['value' => 'direct_plan_purchase', 'label' => 'Compra Plan Directa'],
                    ['value' => 'local_product_purchase', 'label' => 'Compra Producto Local'], 
                    ['value' => 'agency_plan_sale', 'label' => 'Venta Plan Agente'],
                    ['value' => 'marketplace_product_purchase', 'label' => 'Compra Producto Marketplace'],
                    ['value' => 'host_plan_invitation', 'label' => 'Invitación Plan Host'],
                ],
                'receiver_roles' => [
                    ['value' => 'platform', 'label' => 'Alfas'],
                    ['value' => 'business', 'label' => 'Negocios'],
                    ['value' => 'agent', 'label' => 'Agente'],
                    ['value' => 'reseller', 'label' => 'Revendedor'],
                    ['value' => 'host', 'label' => 'Locatario'],
                ],
                'location_contexts' => [
                    ['value' => null, 'label' => 'Ninguno'],
                    ['value' => 'client_location', 'label' => 'Ubicación del Cliente'],
                    ['value' => 'plan_location', 'label' => 'Ubicación del Plan'],
                    ['value' => 'product_location', 'label' => 'Ubicación del Producto'],
                ],
                'geographic_scopes' => [
                    ['value' => null, 'label' => 'Ninguno'],
                    ['value' => 'neighborhood', 'label' => 'Barrio'],
                    ['value' => 'city', 'label' => 'Ciudad'],
                    ['value' => 'state', 'label' => 'Provincia'],
                    ['value' => 'country', 'label' => 'País'],
                ],
                'amount_sources' => [
                    ['value' => 'total_paid', 'label' => 'Total Pagado (Monto Total de Factura)'],
                    ['value' => 'business_expected_price', 'label' => 'Precio Esperado del Negocio'],
                    ['value' => 'platform_markup_amount', 'label' => 'Sobrecargo de Alfas'],
                    ['value' => 'subtotal', 'label' => 'Subtotal (Antes de Impuestos)'],
                    ['value' => 'tax_amount', 'label' => 'Impuestos'],
                    ['value' => 'business_discount_amount', 'label' => 'Descuento del Negocio'],
                    ['value' => 'original_price', 'label' => 'Precio Original (Antes de Descuentos)'],
                ],
                'alfa_modules' => $alfaModules
            ]
        ]);
    }
}