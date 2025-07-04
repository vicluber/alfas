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

        return ProductResource::collection($products);
    }

    public function store(StoreProductRequest $request)
    {
        \DB::beginTransaction();
        try {
            $validatedData = $request->validated();
            
            $file = $this->fileService->createFromFileData($validatedData['file']);
            unset($validatedData['file']);
            $validatedData['file_id'] = $file->id;

            $product = $this->productRepo->create($validatedData);

            \DB::commit();

            return (new ProductResource($product))->response()->setStatusCode(201);
        } catch (\Exception $e) {
            \DB::rollBack();
            \Log::error('Fallo al crear el producto: ' . $e->getMessage());
            return response()->json(['message' => 'Fallo al crear el producto.', 'error' => $e->getMessage()], 500);
        }
    }

    public function show($id)
    {
        return new ProductResource($this->productRepo->find($id));
    }

    public function update(UpdateProductRequest $request, $id)
    {
        $product = $this->productRepo->update($id, $request->validated());
        return new ProductResource($product);
    }

    public function destroy($id)
    {
        $this->productRepo->delete($id);
        return response()->json(['message' => 'Product deleted successfully'], 200);
    }
}
