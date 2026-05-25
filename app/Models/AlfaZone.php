<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class AlfaZone extends Model
{
    protected $fillable = ['name', 'city_id'];

    public function neighborhoods()
    {
        return $this->hasMany(Neighborhood::class);
    }

    public function city()
    {
        return $this->belongsTo(City::class);
    }
}
