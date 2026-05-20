<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use App\Models\File;

class Plan extends Model
{
    use HasFactory;

    protected $fillable = [
        // user_email stores the invited user's email
        'user_email',
        'invoice_id',
        'file_id',
        'token',
        'active',
        'acquisition_method',
        'starting_at',
        'ending_at',
        'city_id',
        'neighborhood_id',
        'alfa_module_id',
        // Temporary address fields for client location (used for revenue distribution)
        'temp_state_id',
        'temp_city_id',
        'temp_neighborhood_id',
    ];

    protected $casts = [
        'active' => 'boolean',
        'starting_at' => 'datetime',
        'ending_at' => 'datetime',
    ];

    public function setUserEmailAttribute($value)
    {
        $this->attributes['user_email'] = strtolower($value);
    }

    public function user()
    {
        // The local key is the email stored in user_email and the owner key is
        // the user's email column. The user record may not exist yet.
        return $this->belongsTo(User::class, 'user_email', 'email');
    }

    public function invoice()
    {
        return $this->belongsTo(Invoice::class);
    }

    public function file()
    {
        return $this->belongsTo(File::class);
    }

    public function city()
    {
        return $this->belongsTo(City::class);
    }

    public function neighborhood()
    {
        return $this->belongsTo(Neighborhood::class);
    }

    public function alfaModule()
    {
        return $this->belongsTo(AlfaModule::class);
    }

    // Temporary address relationships (for revenue distribution)
    public function tempState()
    {
        return $this->belongsTo(State::class, 'temp_state_id');
    }

    public function tempCity()
    {
        return $this->belongsTo(City::class, 'temp_city_id');
    }

    public function tempNeighborhood()
    {
        return $this->belongsTo(Neighborhood::class, 'temp_neighborhood_id');
    }
}
