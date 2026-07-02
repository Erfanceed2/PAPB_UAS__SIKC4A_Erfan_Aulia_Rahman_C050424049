<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class ReportPhoto extends Model
{
    use HasFactory;

    // Disable updated_at since migration only contains created_at
    const UPDATED_AT = null;

    protected $fillable = [
        'report_id',
        'photo_path',
        'photo_type',
        'uploaded_by',
    ];

    /**
     * Report the photo belongs to.
     */
    public function report()
    {
        return $this->belongsTo(Report::class, 'report_id');
    }

    /**
     * User who uploaded the photo.
     */
    public function uploader()
    {
        return $this->belongsTo(User::class, 'uploaded_by');
    }
}
