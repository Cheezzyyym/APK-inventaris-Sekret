<?php

namespace App\Models;

use Illuminate\Foundation\Auth\User as Authenticatable;
use Tymon\JWTAuth\Contracts\JWTSubject; // Tambahkan ini

class User extends Authenticatable implements JWTSubject
{
    // Tambahkan properti fillable ini
    protected $fillable = [
        'name',
        'email',
        'password',
    ];

    // ... (kode lainnya seperti hidden, casts, dll)

    public function getJWTIdentifier()
    {
        return $this->getKey();
    }

    public function getJWTCustomClaims()
    {
        return [];
    }
}