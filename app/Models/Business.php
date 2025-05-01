<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Business extends Model
{
    use HasFactory;

    protected $fillable = [
        'name',
        'location',
        'city_id', // Make sure this is fillable if you want mass assignment
    ];

    public function people()
    {
        return $this->hasMany(Person::class);
    }

    public function products()
    {
        return $this->hasMany(Product::class);
    }

    public function city()
    {
        return $this->belongsTo(City::class);
    }

    public function agreements()
    {
        return $this->hasMany(Agreement::class);
    }
}
