<?php
namespace App\Repositories;

use App\Models\Product;

class ProductRepository
{
    public function getAll()
    {
        return Product::all();
    }

    public function find($id)
    {
        return Product::findOrFail($id);
    }

    public function create(array $data)
    {
        return Product::create($data);
    }

    public function update($id, array $data)
    {
        $product = Product::findOrFail($id);
        $product->update($data);
        return $product;
    }

    public function delete($id)
    {
        $product = Product::findOrFail($id);
        $product->delete();
    }

    public function getByBusiness($businessId)
    {
        return Product::where('business_id', $businessId)->get();
    }

    public function getByCity($cityId)
    {
        return Product::whereHas('business', function ($query) use ($cityId) {
            $query->where('city_id', $cityId);
        })->get();
    }
}
