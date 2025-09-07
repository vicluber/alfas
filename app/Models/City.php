<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class City extends Model
{
    protected $fillable = [
        'name',
        'state_id',
        'postal_code',
        'alfa_zone',
        'nomenclature'
    ];

    protected $casts = [
        'alfa_zone' => 'boolean',
    ];

    public function plans()
    {
        return $this->hasMany(Plan::class);
    }

    public function businesses()
    {
        return $this->hasMany(Business::class);
    }

    public function state()
    {
        return $this->belongsTo(State::class);
    }

    public function neighborhoods()
    {
        return $this->hasMany(Neighborhood::class);
    }

    public function alfaModules()
    {
        return $this->morphToMany(AlfaModule::class, 'modulable', 'modulables', 'modulable_id', 'alfa_module_id');
    }
}
