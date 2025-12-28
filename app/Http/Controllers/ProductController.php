<?php

namespace App\Http\Controllers;

use App\Http\Requests\StoreProductRequest;
use App\Http\Requests\UpdateProductRequest;
use App\Http\Resources\ProductResource;
use App\Models\Product;
use App\Models\Business;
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
            $product->delete();
            \DB::commit();
            return response()->json(['message' => 'Product deleted successfully'], 200);
        } catch (\Exception $e) {
            \DB::rollBack();
            \Log::error('Fallo al eliminar el producto: ' . $e->getMessage());
            return response()->json(['message' => 'Fallo al eliminar el producto.', 'error' => $e->getMessage()], 500);
        }
    }

    public function productsForClient()
    {
        $user = auth()->user();

        if (! $user->hasRole('client')) {
            return response()->json(['message' => 'Acceso no autorizado.'], 403);
        }

        $plan = \App\Models\Plan::where('user_email', $user->email)
            ->where('active', true)
            ->whereDate('starting_date', '<=', now())
            ->whereDate('ending_date', '>=', now())
            ->first();

        if (! $plan) {
            return response()->json(['message' => 'Plan activo no encontrado.'], 404);
        }

        // Filter products based on plan alfa_module and location (neighborhood-specific or city-wide)
        // Note: Minimum discount threshold is enforced at business level in BusinessController::businessesForClient()
        $products = Product::whereHas('business', function ($query) use ($plan) {
            // Always filter by plan's alfa_module first
            $query->where('alfa_module_id', $plan->alfa_module_id);

            if ($plan->neighborhood_id) {
                // Plan is neighborhood-specific, show only products from businesses in that neighborhood
                $query->where('neighborhood_id', $plan->neighborhood_id);
            } else {
                // Plan is city-wide, show products from all businesses in the city
                $query->where('city_id', $plan->city_id);
            }
        })->whereDoesntHave('marketProduct') // Exclude products already listed to marketplace
          ->whereDoesntHave('purchases', function ($query) use ($user) {
            $query->where('user_id', $user->id);
        })->get();

        return ProductResource::collection($products->load(['file', 'categories']));
    }

    public function productsForClientBusiness(Business $business)
    {
        $user = auth()->user();

        if (!$user->hasRole('client')) {
            return response()->json(['message' => 'Acceso no autorizado.'], 403);
        }

        $plan = \App\Models\Plan::where('user_email', $user->email)
            ->where('active', true)
            ->whereDate('starting_date', '<=', now())
            ->whereDate('ending_date', '>=', now())
            ->first();

        if (! $plan) {
            return response()->json(['message' => 'Plan activo no encontrado.'], 404);
        }

        // Validate business alfa_module against plan alfa_module
        if ($business->alfa_module_id !== $plan->alfa_module_id) {
            return response()->json(['message' => 'Negocio no pertenece al módulo del plan.'], 404);
        }

        // Validate business location against plan location
        if ($plan->neighborhood_id) {
            // Plan is neighborhood-specific, business must be in the same neighborhood
            if ($business->neighborhood_id !== $plan->neighborhood_id) {
                return response()->json(['message' => 'Negocio no pertenece al barrio del plan.'], 404);
            }
        } else {
            // Plan is city-wide, business must be in the same city
            if ($business->city_id !== $plan->city_id) {
                return response()->json(['message' => 'Negocio no pertenece a la ciudad del plan.'], 404);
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

        $products = Product::where('business_id', $business->id)
            ->whereDoesntHave('marketProduct')
            ->whereDoesntHave('purchases', function ($query) use ($user) {
                $query->where('user_id', $user->id);
            })
            ->get();

        return ProductResource::collection($products->load(['file', 'categories']));
    }
}
