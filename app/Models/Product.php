<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use App\Models\File;

class Product extends Model
{
    use HasFactory;

    protected $fillable = ['business_id', 'name', 'description', 'price', 'discount_price', 'file_id'];

    public function business()
    {
        return $this->belongsTo(Business::class);
    }

    public function file()
    {
        return $this->belongsTo(File::class);
    }
}
