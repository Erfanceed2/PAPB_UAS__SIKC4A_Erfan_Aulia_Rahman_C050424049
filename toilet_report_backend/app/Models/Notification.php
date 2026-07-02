<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Notification extends Model
{
    use HasFactory;

    // Disable updated_at since migration only contains created_at
    const UPDATED_AT = null;

    protected $fillable = [
        'user_id',
        'report_id',
        'type',
        'title',
        'message',
        'is_read',
        'read_at',
    ];

    protected $casts = [
        'is_read' => 'boolean',
        'read_at' => 'datetime',
    ];

    /**
     * User who receives the notification.
     */
    public function user()
    {
        return $this->belongsTo(User::class, 'user_id');
    }

    /**
     * Report related to the notification.
     */
    public function report()
    {
        return $this->belongsTo(Report::class, 'report_id');
    }
}
