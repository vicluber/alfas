<?php

namespace App\Http\Controllers;

use App\Http\Requests\StoreProductRequest;
use App\Http\Requests\UpdateProductRequest;
use App\Http\Resources\ProductResource;
use App\Repositories\ProductRepository;
use Illuminate\Http\Request;

class ProductController extends Controller
{
    protected $productRepo;

    public function __construct(ProductRepository $productRepo)
    {
        $this->productRepo = $productRepo;
    }

    public function index()
    {
        return ProductResource::collection($this->productRepo->getAll());
    }

    public function store(StoreProductRequest $request)
    {
        $product = $this->productRepo->create($request->validated());
        return new ProductResource($product);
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

    public function getByBusiness()
    {
        $businessId = auth()->user()->person->business_id;
        $products = $this->productRepo->getByBusiness($businessId);
        return ProductResource::collection($products);
    }
}
