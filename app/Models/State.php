<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class State extends Model
{
    protected $fillable = [
        'name',
        'iso31662_code',
    ];

    public function cities()
    {
        return $this->hasMany(City::class);
    }

    public function alfaModules()
    {
        return $this->morphToMany(AlfaModule::class, 'modulable', 'modulables', 'modulable_id', 'alfa_module_id');
    }
}
