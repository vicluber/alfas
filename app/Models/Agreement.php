<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Agreement extends Model
{
    use HasFactory;

    protected $fillable = [
        'business_id',
        'agency_id',
        'start_date',
        'end_date',
        'profit',
    ];

    public function business()
    {
        return $this->belongsTo(Business::class);
    }

    public function agency()
    {
        return $this->belongsTo(Agency::class);
    }
}
