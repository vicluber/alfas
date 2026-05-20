<?php

namespace App\Models;

// use Illuminate\Contracts\Auth\MustVerifyEmail;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;
use Illuminate\Contracts\Auth\MustVerifyEmail;
use App\Notifications\VerifyEmailNotification;
use App\Notifications\ResetPasswordNotification;

class User extends Authenticatable implements MustVerifyEmail
{
    use HasApiTokens, HasFactory, Notifiable;

    /**
     * The attributes that are mass assignable.
     *
     * @var array<int, string>
     */
    protected $fillable = [
        'person_id',
        'username',
        'email',
        'password',
        'role',
        'is_new',
        'alfa_module_id',
        'pays_plan',
    ];

    /**
     * The attributes that should be hidden for serialization.
     *
     * @var array<int, string>
     */
    protected $hidden = [
        'password',
        'remember_token',
    ];

    /**
     * The attributes that should be cast.
     *
     * @var array<string, string>
     */
    protected $casts = [
        'email_verified_at' => 'datetime',
        'password' => 'hashed',
        'pays_plan' => 'boolean',
    ];

    public function setEmailAttribute($value)
    {
        $this->attributes['email'] = strtolower($value);
    }

    public function setUsernameAttribute($value)
    {
        $this->attributes['username'] = strtolower($value);
    }

    public function person()
    {
        return $this->belongsTo(Person::class);
    }

    public function plans()
    {
        return $this->hasMany(Plan::class, 'user_email', 'email');
    }

    public function activePlans()
    {
        return $this->plans()
            ->where('active', true)
            ->where('starting_at', '<=', now())
            ->where('ending_at', '>=', now());
    }

    public function getHasActivePlanAttribute()
    {
        return $this->activePlans()->exists();
    }

    public function getActivePlanAttribute()
    {
        return $this->activePlans()->with('city')->first();
    }

    public function hasRole(string $role): bool
    {
      return $this->role == $role;
    }

    /**
     * Send the email verification notification.
     *
     * @return void
     */
    public function sendEmailVerificationNotification()
    {
        $this->notify(new VerifyEmailNotification);
    }

    /**
     * Send the password reset notification.
     *
     * @param  string  $token
     * @return void
     */
    public function sendPasswordResetNotification($token)
    {
        $this->notify(new ResetPasswordNotification($token));
    }

    public function alfaModule()
    {
        return $this->belongsTo(AlfaModule::class);
    }
}
