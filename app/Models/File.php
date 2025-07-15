<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use App\Models\Plan;

class File extends Model
{
    use HasFactory;

    protected $fillable = ['file_path', 'file_name', 'mime_type'];

    public function plan()
    {
        return $this->hasOne(Plan::class);
    }
}
