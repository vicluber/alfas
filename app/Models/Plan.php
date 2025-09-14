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
        'starting_date',
        'ending_date',
        'city_id',
        'alfa_module_id',
    ];

    protected $casts = [
        'active' => 'boolean',
    ];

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

    public function alfaModule()
    {
        return $this->belongsTo(AlfaModule::class);
    }
}
