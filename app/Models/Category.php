<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Str;

class Category extends Model
{
    use HasFactory;

    protected $fillable = [
        'name',
        'slug',
        'description',
        'color',
        'icon',
        'is_active',
        'alfa_module_id'
    ];

    protected $casts = [
        'is_active' => 'boolean',
    ];

    /**
     * Belongs to an Alfa Module
     */
    public function alfaModule()
    {
        return $this->belongsTo(AlfaModule::class);
    }

    /**
     * Many-to-many relationship with products
     */
    public function products()
    {
        return $this->belongsToMany(Product::class)
                    ->withTimestamps();
    }

    /**
     * Scope to get only active categories
     */
    public function scopeActive($query)
    {
        return $query->where('is_active', true);
    }

    /**
     * Scope to filter categories by alfa module
     */
    public function scopeForModule($query, $alfaModuleId)
    {
        return $query->where('alfa_module_id', $alfaModuleId);
    }

    /**
     * Automatically generate slug when creating/updating
     */
    protected static function boot()
    {
        parent::boot();

        static::creating(function ($category) {
            if (empty($category->slug)) {
                $category->slug = Str::slug($category->name);
            }
        });

        static::updating(function ($category) {
            if ($category->isDirty('name') && empty($category->slug)) {
                $category->slug = Str::slug($category->name);
            }
        });
    }
}
