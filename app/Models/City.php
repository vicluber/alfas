<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class City extends Model
{
    protected $fillable = [
        'name',
    ];

    public function plans()
    {
        return $this->hasMany(Plan::class);
    }

    public function businesses()
    {
        return $this->hasMany(Business::class);
    }
}
