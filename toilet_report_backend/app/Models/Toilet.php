<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Toilet extends Model
{
    use HasFactory;

    protected $fillable = [
        'name',
        'building',
        'floor',
        'toilet_number',
        'type',
        'condition',
        'status',
        'description',
        'photo',
        'latitude',
        'longitude',
    ];

    /**
     * Reports filed for this toilet.
     */
    public function reports()
    {
        return $this->hasMany(Report::class, 'toilet_id');
    }
}
