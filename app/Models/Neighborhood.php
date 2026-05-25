<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Neighborhood extends Model
{
    use HasFactory;

    protected $fillable = [
        'name',
        'district',
        'postal_code',
        'city_id',
        'alfa_zone_id',
    ];

    public function city()
    {
        return $this->belongsTo(City::class);
    }

    public function alfaZone()
    {
        return $this->belongsTo(AlfaZone::class);
    }

    public function alfaModules()
    {
        return $this->morphToMany(AlfaModule::class, 'modulable', 'modulables', 'modulable_id', 'alfa_module_id');
    }
}