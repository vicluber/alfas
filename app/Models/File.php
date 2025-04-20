<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class File extends Model
{
    use HasFactory;

    protected $fillable = ['invoice_id', 'file_path', 'file_name', 'mime_type'];

    public function invoice()
    {
        return $this->belongsTo(Invoice::class);
    }
}
