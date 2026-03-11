<?php
namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Person extends Model
{
    use HasFactory;

    protected $fillable = [
        'first_name',
        'last_name',
        'mp_alias',
        'tax_id',
        'cbu_cvu',
        'city_id',
        'state_id',
        'neighborhood_id',
        'business_id',
        'agency_id',
    ];

    public function business()
    {
        return $this->belongsTo(Business::class);
    }

    public function user()
    {
        return $this->hasOne(User::class);
    }

    public function invoices()
    {
        return $this->hasMany(Invoice::class);
    }

    public function agency()
    {
        return $this->belongsTo(Agency::class);
    }

    public function ownedAgencies()
    {
        return $this->hasMany(Agency::class, 'owner_id');
    }

    public function city()
    {
        return $this->belongsTo(City::class);
    }


    public function state()
    {
        return $this->belongsTo(State::class);
    }

    public function neighborhood()
    {
        return $this->belongsTo(Neighborhood::class);
    }
}
