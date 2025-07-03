<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Invoice extends Model
{
    use HasFactory;

    protected $fillable = [
        'agency_id',
        'total_price',
        'invoice_id',
        'file_id',
    ];

    public function agency()
    {
        return $this->belongsTo(Agency::class);
    }

    public function file()
    {
        return $this->belongsTo(File::class);
    }

    public function plan()
    {
        return $this->hasOne(Plan::class);
    }
}
