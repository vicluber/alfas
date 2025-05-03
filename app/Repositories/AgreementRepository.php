<?php

namespace App\Repositories;

use App\Models\Agreement;

class AgreementRepository
{
    public function all()
    {
        return Agreement::all();
    }

    public function find($id)
    {
        return Agreement::findOrFail($id);
    }

    public function create(array $data)
    {
        return Agreement::create($data);
    }

    public function update(Agreement $agreement, array $data)
    {
        $agreement->update($data);
        return $agreement;
    }

    public function delete(Agreement $agreement)
    {
        return $agreement->delete();
    }
}