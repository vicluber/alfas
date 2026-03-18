<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class AlfaModule extends Model
{
    use HasFactory;

    protected $fillable = [
        'name',
        'client_price',
        'agent_price',
        'market_markup',
        'minimum_discount_threshold',
        'plan_duration',
        'marketplace_listing_duration',
        'purchase_redemption_days',
    ];

    protected $casts = [
        'client_price' => 'decimal:2',
        'agent_price' => 'decimal:2',
        'market_markup' => 'decimal:2',
        'minimum_discount_threshold' => 'decimal:2',
        'marketplace_listing_duration' => 'integer',
        'purchase_redemption_days' => 'integer',
    ];

    public function states()
    {
        return $this->morphedByMany(State::class, 'modulable', 'modulables', 'alfa_module_id', 'modulable_id');
    }

    public function cities()
    {
        return $this->morphedByMany(City::class, 'modulable', 'modulables', 'alfa_module_id', 'modulable_id');
    }

    public function neighborhoods()
    {
        return $this->morphedByMany(Neighborhood::class, 'modulable', 'modulables', 'alfa_module_id', 'modulable_id');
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

    // Entity relationships
    public function businesses()
    {
        return $this->hasMany(Business::class);
    }

    public function users()
    {
        return $this->hasMany(User::class);
    }

    public function products()
    {
        return $this->hasMany(Product::class);
    }

    public function plans()
    {
        return $this->hasMany(Plan::class);
    }

    public function agencies()
    {
        return $this->hasMany(Agency::class);
    }
}
