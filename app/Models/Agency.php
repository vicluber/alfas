<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Agency extends Model
{
    use HasFactory;

    protected $fillable = [
        'name',
        'address',
        'postal_code',
        'city_id',
        'state_id',
        'neighborhood_id',
        'company_email',
        'tax_number',
        'owner_id',
        'alfa_module_id',
    ];

    public function invoices()
    {
        return $this->hasMany(Invoice::class);
    }
    public function agreements()
    {
        return $this->hasMany(Agreement::class);
    }

    public function owner()
    {
        return $this->belongsTo(Person::class, 'owner_id');
    }

    public function city()
    {
        return $this->belongsTo(City::class);
    }

    public function state()
    {
        return $this->belongsTo(State::class);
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
