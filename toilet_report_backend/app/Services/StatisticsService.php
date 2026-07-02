<?php

namespace App\Services;

use App\Models\Report;
use App\Models\Toilet;
use App\Models\User;
use Illuminate\Support\Facades\DB;
use Carbon\Carbon;

class StatisticsService
{
    /**
     * Get statistics for admin dashboard.
     */
    public function getAdminDashboard(): array
    {
        return [
            'total_reports' => Report::count(),
            'pending_reports' => Report::where('status', 'pending')->count(),
            'diproses_reports' => Report::where('status', 'diproses')->count(),
            'selesai_reports' => Report::where('status', 'selesai')->count(),
            'total_toilets' => Toilet::count(),
            'rusak_toilets' => Toilet::whereIn('condition', ['rusak_ringan', 'rusak_berat'])->count(),
            'active_toilets' => Toilet::where('status', 'aktif')->count(),
            'total_users' => User::count(),
        ];
    }

    /**
     * Get statistics for officer dashboard.
     */
    public function getPetugasDashboard(User $user): array
    {
        return [
            'assigned_reports' => Report::where('handled_by', $user->id)->count(),
            'my_pending_reports' => Report::where('handled_by', $user->id)->where('status', 'diproses')->count(),
            'my_completed_reports' => Report::where('handled_by', $user->id)->where('status', 'selesai')->count(),
            'unassigned_pending_reports' => Report::whereNull('handled_by')->where('status', 'pending')->count(),
        ];
    }

    /**
     * Get statistics for student dashboard.
     */
    public function getMahasiswaDashboard(User $user): array
    {
        return [
            'my_total_reports' => Report::where('user_id', $user->id)->count(),
            'my_pending_reports' => Report::where('user_id', $user->id)->where('status', 'pending')->count(),
            'my_completed_reports' => Report::where('user_id', $user->id)->where('status', 'selesai')->count(),
        ];
    }

    /**
     * Get statistics for lecturer dashboard.
     */
    public function getDosenDashboard(User $user): array
    {
        return $this->getMahasiswaDashboard($user);
    }

    /**
     * Get report statistics by date range and status.
     */
    public function getReportStats(): array
    {
        $statusCounts = Report::select('status', DB::raw('count(*) as total'))
            ->groupBy('status')
            ->pluck('total', 'status')
            ->toArray();

        $last7Days = [];
        for ($i = 6; $i >= 0; $i--) {
            $date = Carbon::today()->subDays($i)->format('Y-m-d');
            $count = Report::whereDate('created_at', $date)->count();
            $last7Days[] = [
                'date' => $date,
                'total' => $count
            ];
        }

        return [
            'by_status' => [
                'pending' => $statusCounts['pending'] ?? 0,
                'diproses' => $statusCounts['diproses'] ?? 0,
                'selesai' => $statusCounts['selesai'] ?? 0,
                'ditolak' => $statusCounts['ditolak'] ?? 0,
            ],
            'last_7_days' => $last7Days,
        ];
    }

    /**
     * Get toilet condition breakdown.
     */
    public function getToiletStats(): array
    {
        $conditionCounts = Toilet::select('condition', DB::raw('count(*) as total'))
            ->groupBy('condition')
            ->pluck('total', 'condition')
            ->toArray();

        $statusCounts = Toilet::select('status', DB::raw('count(*) as total'))
            ->groupBy('status')
            ->pluck('total', 'status')
            ->toArray();

        return [
            'by_condition' => [
                'baik' => $conditionCounts['baik'] ?? 0,
                'rusak_ringan' => $conditionCounts['rusak_ringan'] ?? 0,
                'rusak_berat' => $conditionCounts['rusak_berat'] ?? 0,
            ],
            'by_status' => [
                'aktif' => $statusCounts['aktif'] ?? 0,
                'nonaktif' => $statusCounts['nonaktif'] ?? 0,
                'dalam_perbaikan' => $statusCounts['dalam_perbaikan'] ?? 0,
            ]
        ];
    }

    /**
     * Get performance stats of officers.
     */
    public function getPerformanceStats(): array
    {
        $officers = User::where('role', 'petugas')->get();
        $performance = [];

        foreach ($officers as $officer) {
            $completedReports = Report::where('handled_by', $officer->id)
                ->where('status', 'selesai')
                ->whereNotNull('handled_at')
                ->whereNotNull('completed_at')
                ->get();

            $totalTime = 0;
            $count = $completedReports->count();

            foreach ($completedReports as $report) {
                $diff = $report->completed_at->diffInMinutes($report->handled_at);
                $totalTime += $diff;
            }

            $avgTimeMinutes = $count > 0 ? round($totalTime / $count, 2) : 0;

            $performance[] = [
                'officer_id' => $officer->id,
                'officer_name' => $officer->name,
                'completed_count' => $count,
                'avg_handling_time_minutes' => $avgTimeMinutes,
            ];
        }

        return $performance;
    }

    /**
     * Generate CSV export string of all reports.
     */
    public function exportReportsToCsv(): string
    {
        $reports = Report::with(['user', 'toilet', 'category', 'handler'])->get();
        $output = "\xEF\xBB\xBF"; // UTF-8 BOM for Excel Excel compatibility
        $output .= "Kode Laporan,Pelapor,Toilet,Gedung,Lantai,Kategori,Judul,Status,Prioritas,Petugas,Waktu Dibuat,Waktu Selesai,Catatan Petugas\n";

        foreach ($reports as $report) {
            $completedAt = $report->completed_at ? $report->completed_at->toDateTimeString() : '-';
            $handlerName = $report->handler ? $report->handler->name : '-';
            $handlerNotes = $report->handler_notes ? str_replace([",", "\n", "\r"], [' ', ' ', ''], $report->handler_notes) : '-';
            $title = str_replace([",", "\n", "\r"], [' ', ' ', ''], $report->title);

            $output .= sprintf(
                "%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s\n",
                $report->report_code,
                $report->user->name,
                $report->toilet->name,
                $report->toilet->building,
                $report->toilet->floor,
                $report->category->name,
                $title,
                $report->status,
                $report->priority,
                $handlerName,
                $report->created_at->toDateTimeString(),
                $completedAt,
                $handlerNotes
            );
        }

        return $output;
    }
}
