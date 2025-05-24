<?php

namespace App\Repositories;

use App\Models\State;

class StateRepository
{
    public function all()
    {
        return State::all();
    }

    public function find($id)
    {
        return State::findOrFail($id);
    }

    public function create(array $data)
    {
        return State::create($data);
    }

    public function update(State $state, array $data)
    {
        $state->update($data);
        return $state;
    }

    public function delete(State $state)
    {
        return $state->delete();
    }
}
