<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use App\Models\Plan;

class File extends Model
{
    use HasFactory;

    protected $fillable = ['file_path', 'file_name', 'mime_type'];

    protected $appends = ['full_url'];

    public function plan()
    {
        return $this->hasOne(Plan::class);
    }

    /**
     * Get the full URL for the file.
     * Uses external storage URL if configured (for FTP), otherwise local /storage/ path.
     */
    public function getFullUrlAttribute(): string
    {
        $externalUrl = config('filesystems.external_storage_url');

        if ($externalUrl) {
            return rtrim($externalUrl, '/') . '/' . $this->file_path;
        }

        return '/storage/' . $this->file_path;
    }
}
