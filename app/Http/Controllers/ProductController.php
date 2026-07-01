<?php

namespace App\Http\Controllers;

use App\Http\Requests\StoreProductRequest;
use App\Http\Requests\UpdateProductRequest;
use App\Http\Resources\ProductResource;
use App\Models\Product;
use App\Models\Business;
use App\Models\City;
use App\Models\Neighborhood;
use App\Models\RevenueDistributionRule;
use App\Services\FileService;

class ProductController extends Controller
{
    protected $fileService;

    public function __construct(FileService $fileService)
    {
        $this->fileService = $fileService;
    }

    public function index()
    {
        $user = auth()->user();

        if ($user->hasRole('admin')) {
            $products = Product::all();
        } 
        elseif ($user->hasRole('business_user')) {
            $businessId = $user->person->business_id;
            if (!$businessId) {
              return response()->json(['message' => 'No se encontro el negocio asociado al usuario.'], 403);
            }
            $products = Product::where('business_id', $businessId)->get();
        } 
        else {
            return response()->json(['message' => 'Acceso no autorizado.'], 403);
        }

        // Carga las relaciones 'file' y 'categories' para asegurar que se incluyan en la respuesta.
        return ProductResource::collection($products->load(['file', 'categories']));
    }

    public function store(StoreProductRequest $request)
    {
        \DB::beginTransaction();
        try {
            $validatedData = $request->validated();

            // Verify business has MercadoPago connected
            $business = Business::find($validatedData['business_id']);
            if (!$business) {
                \DB::rollBack();
                return response()->json([
                    'message' => 'Negocio no encontrado.'
                ], 404);
            }

            if (!$business->hasMercadoPagoConnected()) {
                \DB::rollBack();
                return response()->json([
                    'message' => 'Debes conectar tu cuenta de MercadoPago antes de poder publicar productos.',
                    'error_code' => 'MERCADOPAGO_NOT_CONNECTED'
                ], 403);
            }

            // Verify business has not reached maximum product limit (15)
            if ($business->hasReachedMaxProducts()) {
                \DB::rollBack();
                return response()->json([
                    'message' => 'Has alcanzado el límite máximo de 15 productos. No puedes crear más productos.',
                    'error_code' => 'MAX_PRODUCTS_REACHED'
                ], 403);
            }

            $file = $this->fileService->createFromFileData($validatedData['file']);
            $validatedData['file_id'] = $file->id;
            unset($validatedData['file']);

            $product = Product::create($validatedData);

            // Attach categories if provided
            if (isset($validatedData['categories']) && is_array($validatedData['categories'])) {
                $product->categories()->attach($validatedData['categories']);
            }

            \DB::commit();

            return (new ProductResource($product->load(['file', 'categories'])))->response()->setStatusCode(201);
        } catch (\Exception $e) {
            \DB::rollBack();
            \Log::error('Fallo al crear el producto: ' . $e->getMessage());
            return response()->json(['message' => 'Fallo al crear el producto.', 'error' => $e->getMessage()], 500);
        }
    }

    public function show($id)
    {
        $product = Product::findOrFail($id);
        return new ProductResource($product->load(['file', 'categories']));
    }

    public function update(UpdateProductRequest $request, $id)
    {
        \DB::beginTransaction();
        try {
            $validatedData = $request->validated();
            $product = Product::findOrFail($id);

            // Verify business has MercadoPago connected
            $business = $product->business;
            if (!$business->hasMercadoPagoConnected()) {
                \DB::rollBack();
                return response()->json([
                    'message' => 'Tu negocio debe tener MercadoPago conectado para modificar productos.',
                    'error_code' => 'MERCADOPAGO_NOT_CONNECTED'
                ], 403);
            }

            if (isset($validatedData['file'])) {
                if ($product->file_id) {
                    $this->fileService->delete($product->file_id);
                }

                $file = $this->fileService->createFromFileData($validatedData['file']);
                $validatedData['file_id'] = $file->id;
                unset($validatedData['file']);
            }

            $product->update($validatedData);

            // Sync categories if provided
            if (isset($validatedData['categories']) && is_array($validatedData['categories'])) {
                $product->categories()->sync($validatedData['categories']);
            }

            \DB::commit();
            return new ProductResource($product->load(['file', 'categories']));
        } catch (\Exception $e) {
            \DB::rollBack();
            \Log::error('Fallo al actualizar el producto: ' . $e->getMessage());
            return response()->json(['message' => 'Fallo al actualizar el producto.', 'error' => $e->getMessage()], 500);
        }
    }

    public function destroy($id)
    {
        \DB::beginTransaction();
        try {
            $product = Product::findOrFail($id);

            // Delete associated file from storage (FTP or local)
            if ($product->file_id) {
                $this->fileService->delete($product->file_id);
            }

            $product->delete();
            \DB::commit();
            return response()->json(['message' => 'Product deleted successfully'], 200);
        } catch (\Exception $e) {
            \DB::rollBack();
            \Log::error('Fallo al eliminar el producto: ' . $e->getMessage());
            return response()->json(['message' => 'Fallo al eliminar el producto.', 'error' => $e->getMessage()], 500);
        }
    }

    public function productsForClientBusiness(Business $business)
    {
        $user = auth()->user();

        if (!$user->hasRole('client')) {
            return response()->json(['message' => 'Acceso no autorizado.'], 403);
        }

        $plan = \App\Models\Plan::where('user_email', $user->email)
            ->where('active', true)
            ->where('starting_at', '<=', now())
            ->where('ending_at', '>=', now())
            ->first();

        if (! $plan) {
            return response()->json(['message' => 'Plan activo no encontrado.'], 404);
        }

        // Validate business alfa_module against plan alfa_module
        if ($business->alfa_module_id !== $plan->alfa_module_id) {
            return response()->json(['message' => 'Negocio no pertenece al módulo del plan.'], 404);
        }

        // Validate business location against the plan's geographic scope, using the
        // same rules as BusinessController::businessesForClient: Turismo-style modules
        // match by city ('city'); every other module matches by zone ('zone', default).
        $geographicScope = RevenueDistributionRule::where('alfa_module_id', $plan->alfa_module_id)
            ->where('location_context', 'plan_location')
            ->where('receiver_role', 'business')
            ->value('geographic_scope') ?? 'zone';

        $city = City::find($plan->city_id);

        if ($geographicScope === 'city' || ! ($city && $city->alfa_zone)) {
            // City-based module (e.g. Turismo), or a zone-based module in a non-zoned
            // city: the business must be in the plan's city.
            if ($business->city_id !== $plan->city_id) {
                return response()->json(['message' => 'Negocio no pertenece a la ciudad del plan.'], 404);
            }
        } else {
            // Zone-based module in a zoned city: the business must belong to the same
            // alfa_zone as the plan's neighborhood.
            if (! $plan->neighborhood_id) {
                return response()->json(['message' => 'El plan no tiene un barrio asignado y no se puede resolver su zona.'], 422);
            }
            $planZoneId = Neighborhood::where('id', $plan->neighborhood_id)->value('alfa_zone_id');
            if ($planZoneId === null) {
                return response()->json(['message' => 'El barrio del plan no está asignado a ninguna zona.'], 422);
            }
            $businessZoneId = Neighborhood::where('id', $business->neighborhood_id)->value('alfa_zone_id');
            if ($businessZoneId === null || $businessZoneId !== $planZoneId) {
                return response()->json(['message' => 'Negocio no pertenece a la zona del plan.'], 404);
            }
        }

        // CRITICAL: Check if business has met minimum discount threshold
        $business->load('alfaModule');
        $totalDiscounts = Product::where('business_id', $business->id)
            ->selectRaw('SUM(price * discount / 100) as total')
            ->value('total') ?? 0;

        if ($totalDiscounts < $business->alfaModule->minimum_discount_threshold) {
            return response()->json(['message' => 'El negocio no ha alcanzado el mínimo de descuentos requerido.'], 403);
        }

        // Check if business has MercadoPago connected
        if (!$business->hasMercadoPagoConnected()) {
            return response()->json(['message' => 'El negocio no está disponible en este momento.'], 403);
        }

        // Check if business has the required number of products (7-10)
        $productCount = Product::where('business_id', $business->id)->count();
        if ($productCount < 7 || $productCount > 10) {
            return response()->json(['message' => 'El negocio no cumple con los requisitos de productos publicados.'], 403);
        }

        // Get all products with purchase status for this user
        $products = Product::where('business_id', $business->id)
            ->with(['file', 'categories'])
            ->get()
            ->map(function ($product) use ($user, $plan) {
                // Scope to purchases made within the current plan period only,
                // so products used in a previous plan don't block re-purchasing
                $purchase = \App\Models\Purchase::where('product_id', $product->id)
                    ->where('user_id', $user->id)
                    ->whereIn('status', ['paid', 'used'])
                    ->where('created_at', '>=', $plan->starting_at)
                    ->with('invoice')
                    ->latest()
                    ->first();

                // Add purchase information to product
                // Note: 'available' is a computed value (no purchase exists or it expired), not a database status
                // Database only stores: 'paid' (purchased, not used), 'used' (already consumed), 'expired'
                $product->purchase_status = $purchase ? $purchase->status : 'available';
                $product->reference_code = $purchase ? $purchase->invoice->invoice_id : null;
                $product->purchased_at = $purchase ? $purchase->created_at : null;
                $product->purchase_expires_at = $purchase ? $purchase->expires_at : null;

                return $product;
            });

        return ProductResource::collection($products);
    }
}
