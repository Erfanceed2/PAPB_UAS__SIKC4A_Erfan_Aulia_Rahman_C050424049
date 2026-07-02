<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Attributes\ObservedBy;
use App\Observers\ReportObserver;

#[ObservedBy(ReportObserver::class)]
class Report extends Model
{
    use HasFactory;

    protected $fillable = [
        'report_code',
        'user_id',
        'toilet_id',
        'category_id',
        'title',
        'description',
        'status',
        'priority',
        'handled_by',
        'handled_at',
        'completed_at',
        'handler_notes',
        'rejection_reason',
    ];

    protected $casts = [
        'handled_at' => 'datetime',
        'completed_at' => 'datetime',
    ];

    /**
     * Boot function to generate unique daily report code.
     */
    protected static function boot()
    {
        parent::boot();

        static::creating(function ($report) {
            $date = now()->format('Ymd');
            $prefix = 'RPT-' . $date . '-';

            // Find the highest sequence number for today's reports
            $lastReport = self::where('report_code', 'like', $prefix . '%')
                ->orderBy('report_code', 'desc')
                ->first();

            $sequence = 1;
            if ($lastReport) {
                $parts = explode('-', $lastReport->report_code);
                $lastSequence = (int) end($parts);
                $sequence = $lastSequence + 1;
            }

            $report->report_code = $prefix . str_pad($sequence, 4, '0', STR_PAD_LEFT);
        });
    }

    /**
     * User who submitted the report.
     */
    public function user()
    {
        return $this->belongsTo(User::class, 'user_id');
    }

    /**
     * Toilet being reported.
     */
    public function toilet()
    {
        return $this->belongsTo(Toilet::class, 'toilet_id');
    }

    /**
     * Category of damage.
     */
    public function category()
    {
        return $this->belongsTo(DamageCategory::class, 'category_id');
    }

    /**
     * Officer handling the report.
     */
    public function handler()
    {
        return $this->belongsTo(User::class, 'handled_by');
    }

    /**
     * Photos attached to the report.
     */
    public function photos()
    {
        return $this->hasMany(ReportPhoto::class, 'report_id');
    }
}
