<?php

namespace App\Observers;

use App\Models\Report;
use App\Services\NotificationService;

class ReportObserver
{
    protected $notificationService;

    public function __construct(NotificationService $notificationService)
    {
        $this->notificationService = $notificationService;
    }

    /**
     * Handle the Report "created" event.
     */
    public function created(Report $report): void
    {
        $this->notificationService->notifyOfficers(
            "Laporan Baru Masuk: {$report->report_code}",
            "Laporan baru untuk toilet '{$report->toilet->name}' oleh pelapor '{$report->user->name}'",
            $report->id
        );

        if ($report->priority === 'tinggi') {
            $this->notificationService->notifyAdmins(
                "Laporan Prioritas Tinggi: {$report->report_code}",
                "Laporan prioritas tinggi masuk untuk toilet '{$report->toilet->name}'",
                $report->id
            );
        }
    }

    /**
     * Handle the Report "updated" event.
     */
    public function updated(Report $report): void
    {
        if ($report->isDirty('status')) {
            $status = $report->status;
            $pelapor = $report->user;

            if ($pelapor) {
                switch ($status) {
                    case 'diproses':
                        $this->notificationService->send(
                            $pelapor,
                            'report_updated',
                            "Laporan Diproses: {$report->report_code}",
                            "Laporan Anda sedang ditangani oleh petugas kebersihan.",
                            $report->id
                        );
                        break;
                    case 'selesai':
                        $this->notificationService->send(
                            $pelapor,
                            'report_updated',
                            "Laporan Selesai: {$report->report_code}",
                            "Laporan Anda telah diselesaikan. Catatan petugas: " . ($report->handler_notes ?? '-'),
                            $report->id
                        );
                        break;
                    case 'ditolak':
                        $this->notificationService->send(
                            $pelapor,
                            'report_updated',
                            "Laporan Ditolak: {$report->report_code}",
                            "Laporan Anda ditolak dengan alasan: " . ($report->rejection_reason ?? '-'),
                            $report->id
                        );
                        break;
                }
            }
        }
    }
}
