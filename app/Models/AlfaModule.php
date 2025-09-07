<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class AlfaModule extends Model
{
    use HasFactory;

    protected $fillable = [
        'name',
    ];

    public function states()
    {
        return $this->morphedByMany(State::class, 'modulable', 'modulables');
    }

    public function cities()
    {
        return $this->morphedByMany(City::class, 'modulable', 'modulables');
    }

    public function neighborhoods()
    {
        return $this->morphedByMany(Neighborhood::class, 'modulable', 'modulables');
    }

    public function allPlaces()
    {
        return [
            'states' => $this->states,
            'cities' => $this->cities, 
            'neighborhoods' => $this->neighborhoods
        ];
    }

    public function scopeWithAllPlaces($query)
    {
        return $query->with(['states', 'cities', 'neighborhoods']);
    }
}
