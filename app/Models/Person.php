<?php
namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Person extends Model
{
    use HasFactory;

    protected $fillable = [
        'first_name', 'last_name', 'address', 'tax_number'
    ];

    public function business()
    {
        return $this->belongsTo(Business::class);
    }

    public function user()
    {
        return $this->hasOne(User::class);
    }

    public function invoices()
    {
        return $this->hasMany(Invoice::class);
    }

    public function agencies()
    {
        return $this->belongsTo(Agencies::class);
    }
}
;