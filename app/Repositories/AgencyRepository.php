<?php

namespace App\Repositories;

use App\Models\Agency;

class AgencyRepository
{
    public function all()
    {
        return Agency::all();
    }

    public function find($id)
    {
        return Agency::findOrFail($id);
    }

    public function create(array $data)
    {
        return Agency::create($data);
    }

    public function update(Agency $agency, array $data)
    {
        $agency->update($data);
        return $agency;
    }

    public function delete(Agency $agency)
    {
        return $agency->delete();
    }
}
