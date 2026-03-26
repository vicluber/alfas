<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use App\Models\File;

class Business extends Model
{
    use HasFactory;

    protected $fillable = [
        'name',
        'company_email',
        'address',
        'city_id',
        'state_id',
        'neighborhood_id',
        'role',
        'tax_number',
        'logo_id',
        'alfa_module_id',
        'mp_access_token',
        'mp_refresh_token',
        'mp_user_id',
        'mp_public_key',
        'mp_token_expires_at',
    ];

    protected $casts = [
        'mp_token_expires_at' => 'datetime',
    ];

    public function people()
    {
        return $this->hasMany(Person::class);
    }

    public function products()
    {
        return $this->hasMany(Product::class);
    }

    public function city()
    {
        return $this->belongsTo(City::class);
    }


    public function agreements()
    {
        return $this->hasMany(Agreement::class);
    }

    public function logo()
    {
        return $this->belongsTo(File::class, 'logo_id');
    }

    public function alfaModule()
    {
        return $this->belongsTo(AlfaModule::class);
    }

    public function state()
    {
        return $this->belongsTo(State::class);
    }

    public function neighborhood()
    {
        return $this->belongsTo(Neighborhood::class);
    }

    /**
     * Scope to filter businesses that meet the minimum discount threshold
     * required by their alfa_module to publish products
     */
    public function scopeMeetingMinimumDiscount($query)
    {
        return $query->whereHas('alfaModule', function($moduleQuery) {
            $moduleQuery->whereRaw('
                (SELECT COALESCE(SUM(p.price * p.discount / 100), 0)
                 FROM products p
                 WHERE p.business_id = businesses.id) >= alfa_modules.minimum_discount_threshold
            ');
        });
    }

    /**
     * Scope to filter businesses that have the required number of products (7-15)
     * to be visible to clients
     */
    public function scopeMeetingProductCount($query)
    {
        return $query->whereRaw('
            (SELECT COUNT(*) FROM products WHERE products.business_id = businesses.id) >= 7
            AND
            (SELECT COUNT(*) FROM products WHERE products.business_id = businesses.id) <= 15
        ');
    }

    /**
     * Check if business has reached the maximum allowed products (15)
     */
    public function hasReachedMaxProducts(): bool
    {
        return $this->products()->count() >= 15;
    }

    /**
     * Check if business has MercadoPago connected via OAuth
     * Verifies token exists AND is not expired (DB check only)
     * Note: For live validation, use MercadoPagoService::validateAccessToken()
     */
    public function hasMercadoPagoConnected(): bool
    {
        // Check if token exists
        if (empty($this->mp_access_token) || empty($this->mp_user_id)) {
            return false;
        }

        // Check if token is expired
        if ($this->mp_token_expires_at && now()->isAfter($this->mp_token_expires_at)) {
            return false;
        }

        return true;
    }
}
