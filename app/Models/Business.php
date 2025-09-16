<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use App\Models\File;

class Business extends Model
{
    use HasFactory;

    protected $fillable = [
        'name',
        'address',
        'postal_code',
        'city_id',
        'state_id',
        'neighborhood_id',
        'role',
        'tax_number',
        'logo_id',
        'alfa_module_id',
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

    public function state()
    {
        return $this->belongsTo(State::class);
    }

    public function agreements()
    {
        return $this->hasMany(Agreement::class);
    }

    public function logo()
    {
        return $this->belongsTo(File::class, 'logo_id');
    }

    public function alfaModule()
    {
        return $this->belongsTo(AlfaModule::class);
    }

    public function neighborhood()
    {
        return $this->belongsTo(Neighborhood::class);
    }
}
