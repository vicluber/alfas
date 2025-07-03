<?php

namespace App\Http\Controllers;

use App\Http\Requests\StoreBusinessRequest;
use App\Http\Requests\UpdateBusinessRequest;
use App\Http\Resources\BusinessResource;
use App\Repositories\BusinessRepository;
use App\Repositories\ProductRepository;
use Illuminate\Http\Request;

class BusinessController extends Controller
{
    protected $businessRepo;
    protected $productRepo;

    public function __construct(BusinessRepository $businessRepo, ProductRepository $productRepo)
    {
        $this->businessRepo = $businessRepo;
        $this->productRepo = $productRepo;
    }

    public function index()
    {
        return BusinessResource::collection($this->businessRepo->getAll());
    }

    public function store(StoreBusinessRequest $request)
    {
        $business = $this->businessRepo->create($request->validated());
        return new BusinessResource($business);
    }

    public function show($id)
    {
        return new BusinessResource($this->businessRepo->find($id));
    }

    public function createProduct(Request $request)
    {
      \DB::beginTransaction();

      try{

        \Log::info('Datos recibidos:', $request->all());

        $fileId = null;
        if ($request->has('file')) {
            $fileData = $request->input('file');
            $file = \App\Models\File::create([
                'file_name' => $fileData['original_file_name'],
                'mime_type' => $fileData['mime_type'],
                'file_path' => $fileData['stored_file_name'],
            ]);
            $fileId = $file->id;
        }

        $product = $this->productRepo->create([
          'business_id' => $request->input('business_id'),
          'name' => $request->input('name'),
          'description' => $request->input('description'),
          'price' => $request->input('price'),
          'discount_price' => $request->input('discount_price'),
          'file_id' => $fileId,
        ]);


        \DB::commit();

        return response()->json([
          'message' => 'Product created successfully.',
          'id' => $product->id,
          'business_id' => $product->business_id,
          'name' => $product->name,
          'description' => $product->description,
          'price' => $product->price,
          'discount_price' => $product->discount_price,
          'file_id' => $product->file_id,
        ], 201);
      } catch (\Exception $e) {
          \DB::rollBack();

          return response()->json([
              'message' => 'Failed to create product.',
              'error' => $e->getMessage(),
          ], 500);
      }
    }

    public function update(UpdateBusinessRequest $request, $id)
    {
        $business = $this->businessRepo->update($id, $request->validated());
        return new BusinessResource($business);
    }

    public function destroy($id)
    {
        $this->businessRepo->delete($id);
        return response()->json(['message' => 'Business deleted successfully'], 200);
    }
}
