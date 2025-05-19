<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Invoice extends Model
{
    use HasFactory;

    protected $fillable = [
        'person_id',
        'agency_id',
        'total_price',
        'invoice_id',
    ];

    public function person()
    {
        return $this->belongsTo(Person::class);
    }

    public function agency()
    {
        return $this->belongsTo(Agency::class);
    }

    public function file()
    {
        return $this->hasOne(File::class);
    }

    public function plan()
    {
        return $this->hasOne(Plan::class);
    }
}
