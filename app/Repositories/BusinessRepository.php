<?php
namespace App\Repositories;

use App\Models\Business;

class BusinessRepository
{
    public function getAll()
    {
        return Business::all();
    }

    public function find($id)
    {
        return Business::findOrFail($id);
    }

    public function create(array $data)
    {
        return Business::create($data);
    }

    public function update($id, array $data)
    {
        $business = Business::findOrFail($id);
        $business->update($data);
        return $business;
    }

    public function delete($id)
    {
        $business = Business::findOrFail($id);
        $business->delete();
    }
}
