<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Invoice extends Model
{
    use HasFactory;

    protected $fillable = [
        'total_price',
        'invoice_id',
    ];

    public function plan()
    {
        return $this->hasOne(Plan::class);
    }
}
