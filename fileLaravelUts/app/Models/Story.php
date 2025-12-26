<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Story extends Model
{
    use HasFactory;

    protected $fillable = [
        'user_id',
        'media_url',
        'media_type',
        'views_count',
        'expires_at',
    ];

    protected $casts = [
        'expires_at' => 'datetime',
        'created_at' => 'datetime',
        'updated_at' => 'datetime',
    ];

    // Relationships
    public function user()
    {
        return $this->belongsTo(User::class);
    }

    // Check if story is expired
    public function isExpired()
    {
        return $this->expires_at->isPast();
    }

    // Scope to get only active stories
    public function scopeActive($query)
    {
        return $query->where('expires_at', '>', now());
    }
}
