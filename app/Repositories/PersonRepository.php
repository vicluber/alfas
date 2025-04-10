<?php
namespace App\Repositories;

use App\Models\Person;

class PersonRepository
{
    public function getAll()
    {
        return Person::all();
    }

    public function find($id)
    {
        return Person::findOrFail($id);
    }

    public function create(array $data)
    {
        return Person::create($data);
    }

    public function update($id, array $data)
    {
        $person = Person::findOrFail($id);
        $person->update($data);
        return $person;
    }

    public function delete($id)
    {
        $person = Person::findOrFail($id);
        $person->delete();
    }
}
