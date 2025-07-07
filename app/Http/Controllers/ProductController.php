<?php

namespace App\Http\Controllers;

use App\Http\Requests\StoreProductRequest;
use App\Http\Requests\UpdateProductRequest;
use App\Http\Resources\ProductResource;
use App\Repositories\ProductRepository;
use Illuminate\Http\Request;
use App\Services\FileService;

class ProductController extends Controller
{
    protected $productRepo;

    public function __construct(ProductRepository $productRepo, FileService $fileService)
    {
        $this->productRepo = $productRepo;
        $this->fileService = $fileService;
    }

    public function index()
    {
        $user = auth()->user();

        if ($user->hasRole('admin')) {
            $products = $this->productRepo->getAll();
        } 
        elseif ($user->hasRole('business_user')) {
            $businessId = $user->person->business_id;
            if (!$businessId) {
              return response()->json(['message' => 'No se encontro el negocio asociado al usuario.'], 403);
            }
            $products = $this->productRepo->getByBusiness($businessId);
        } 
        else {
            return response()->json(['message' => 'Acceso no autorizado.'], 403);
        }

        // Carga la relación 'file' para asegurar que se incluya en la respuesta.
        return ProductResource::collection($products->load('file'));
    }

    public function store(StoreProductRequest $request)
    {
        \DB::beginTransaction();
        try {
            $validatedData = $request->validated();

            $file = $this->fileService->createFromFileData($validatedData['file']);
            $validatedData['file_id'] = $file->id;
            unset($validatedData['file']);

            $product = $this->productRepo->create($validatedData);

            \DB::commit();

            return (new ProductResource($product->load('file')))->response()->setStatusCode(201);
        } catch (\Exception $e) {
            \DB::rollBack();
            \Log::error('Fallo al crear el producto: ' . $e->getMessage());
            return response()->json(['message' => 'Fallo al crear el producto.', 'error' => $e->getMessage()], 500);
        }
    }

    public function show($id)
    {
        $product = $this->productRepo->find($id);
        return new ProductResource($product->load('file'));
    }

    public function update(UpdateProductRequest $request, $id)
    {
        \DB::beginTransaction();
        try {
            $validatedData = $request->validated();
            $product = $this->productRepo->find($id);

            if (isset($validatedData['file'])) {
                if ($product->file_id) {
                    $this->fileService->delete($product->file_id);
                }

                $file = $this->fileService->createFromFileData($validatedData['file']);
                $validatedData['file_id'] = $file->id;
                unset($validatedData['file']);
            }

            $updatedProduct = $this->productRepo->update($id, $validatedData);
            \DB::commit();
            return new ProductResource($updatedProduct->load('file'));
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
            $this->productRepo->delete($id);
            \DB::commit();
            return response()->json(['message' => 'Product deleted successfully'], 200);
        } catch (\Exception $e) {
            \DB::rollBack();
            \Log::error('Fallo al eliminar el producto: ' . $e->getMessage());
            return response()->json(['message' => 'Fallo al eliminar el producto.', 'error' => $e->getMessage()], 500);
        }
    }

    public function productsForTourist()
    {
        $user = auth()->user();

        if (! $user->hasRole('tourist')) {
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

        $products = $this->productRepo->getByCity($plan->city_id);

        return ProductResource::collection($products->load('file'));
    }
}
