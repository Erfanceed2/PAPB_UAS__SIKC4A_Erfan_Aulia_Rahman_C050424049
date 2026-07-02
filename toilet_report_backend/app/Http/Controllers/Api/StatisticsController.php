<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Services\StatisticsService;
use App\Traits\BaseResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class StatisticsController extends Controller
{
    use BaseResponse;

    protected $statisticsService;

    public function __construct(StatisticsService $statisticsService)
    {
        $this->statisticsService = $statisticsService;
    }

    /**
     * Get report statistics (by date, status).
     */
    public function reports(Request $request): JsonResponse
    {
        if ($request->user()->role !== 'admin') {
            return $this->errorResponse('Tidak memiliki akses (role)', 403);
        }

        $stats = $this->statisticsService->getReportStats();
        return $this->successResponse($stats, 'Statistik laporan berhasil diambil');
    }

    /**
     * Get toilet condition statistics.
     */
    public function toilets(Request $request): JsonResponse
    {
        if ($request->user()->role !== 'admin') {
            return $this->errorResponse('Tidak memiliki akses (role)', 403);
        }

        $stats = $this->statisticsService->getToiletStats();
        return $this->successResponse($stats, 'Statistik toilet berhasil diambil');
    }

    /**
     * Get performance statistics of officers.
     */
    public function performance(Request $request): JsonResponse
    {
        if ($request->user()->role !== 'admin') {
            return $this->errorResponse('Tidak memiliki akses (role)', 403);
        }

        $stats = $this->statisticsService->getPerformanceStats();
        return $this->successResponse($stats, 'Statistik kinerja petugas berhasil diambil');
    }

    /**
     * Export reports to CSV.
     */
    public function export(Request $request): Response
    {
        if ($request->user()->role !== 'admin') {
            return response()->json([
                'success' => false,
                'message' => 'Tidak memiliki akses (role)',
            ], 403);
        }

        $csvContent = $this->statisticsService->exportReportsToCsv();
        $fileName = 'laporan_kerusakan_' . now()->format('YmdHis') . '.csv';

        return response($csvContent, 200, [
            'Content-Type' => 'text/csv; charset=UTF-8',
            'Content-Disposition' => 'attachment; filename="' . $fileName . '"',
            'Pragma' => 'no-cache',
            'Expires' => '0',
        ]);
    }
}
