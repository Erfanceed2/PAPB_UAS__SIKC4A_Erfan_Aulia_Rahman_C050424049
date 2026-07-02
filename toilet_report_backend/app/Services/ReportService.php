<?php

namespace App\Services;

use App\Models\Report;
use App\Models\Toilet;
use App\Models\ReportPhoto;
use App\Models\User;
use Illuminate\Support\Facades\DB;

class ReportService
{
    protected $fileUploadService;

    public function __construct(FileUploadService $fileUploadService)
    {
        $this->fileUploadService = $fileUploadService;
    }

    /**
     * Create a new damage report.
     */
    public function createReport(User $user, array $data): Report
    {
        return DB::transaction(function () use ($user, $data) {
            $report = Report::create([
                'user_id' => $user->id,
                'toilet_id' => $data['toilet_id'],
                'category_id' => $data['category_id'],
                'title' => $data['title'],
                'description' => $data['description'],
                'priority' => $data['priority'],
                'status' => 'pending',
            ]);

            if (isset($data['photos']) && is_array($data['photos'])) {
                foreach ($data['photos'] as $photoFile) {
                    $path = $this->fileUploadService->uploadImage($photoFile, "reports/{$report->id}");
                    ReportPhoto::create([
                        'report_id' => $report->id,
                        'photo_path' => $path,
                        'photo_type' => 'before',
                        'uploaded_by' => $user->id,
                        'created_at' => now(),
                    ]);
                }
            }

            $toilet = Toilet::find($data['toilet_id']);
            if ($toilet && $toilet->condition === 'baik') {
                $toilet->condition = $data['priority'] === 'tinggi' ? 'rusak_berat' : 'rusak_ringan';
                $toilet->save();
            }

            return $report;
        });
    }

    /**
     * Update status of an existing report.
     */
    public function updateStatus(Report $report, User $user, array $data): Report
    {
        return DB::transaction(function () use ($report, $user, $data) {
            $status = $data['status'];
            $updateData = ['status' => $status];

            if ($status === 'diproses') {
                $updateData['handled_by'] = $data['handled_by'] ?? $user->id;
                $updateData['handled_at'] = now();

                $toilet = $report->toilet;
                if ($toilet) {
                    $toilet->status = 'dalam_perbaikan';
                    $toilet->save();
                }
            } elseif ($status === 'selesai') {
                $updateData['completed_at'] = now();
                $updateData['handler_notes'] = $data['handler_notes'];

                if (isset($data['photo'])) {
                    $path = $this->fileUploadService->uploadImage($data['photo'], "reports/{$report->id}");
                    ReportPhoto::create([
                        'report_id' => $report->id,
                        'photo_path' => $path,
                        'photo_type' => 'after',
                        'uploaded_by' => $user->id,
                        'created_at' => now(),
                    ]);
                }

                $toilet = $report->toilet;
                if ($toilet) {
                    $toilet->status = 'aktif';
                    $toilet->condition = 'baik';
                    $toilet->save();
                }
            } elseif ($status === 'ditolak') {
                $updateData['rejection_reason'] = $data['rejection_reason'];

                $toilet = $report->toilet;
                if ($toilet) {
                    $hasOtherReports = Report::where('toilet_id', $toilet->id)
                        ->whereIn('status', ['pending', 'diproses'])
                        ->where('id', '!=', $report->id)
                        ->exists();
                    if (!$hasOtherReports) {
                        $toilet->status = 'aktif';
                        $toilet->condition = 'baik';
                        $toilet->save();
                    }
                }
            }

            $report->update($updateData);

            return $report->fresh();
        });
    }
}
