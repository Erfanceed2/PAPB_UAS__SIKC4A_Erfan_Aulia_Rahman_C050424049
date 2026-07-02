<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Services\StatisticsService;
use App\Traits\BaseResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class DashboardController extends Controller
{
    use BaseResponse;

    protected $statisticsService;

    public function __construct(StatisticsService $statisticsService)
    {
        $this->statisticsService = $statisticsService;
    }

    /**
     * Admin Dashboard.
     */
    public function admin(Request $request): JsonResponse
    {
        if ($request->user()->role !== 'admin') {
            return $this->errorResponse('Tidak memiliki akses (role)', 403);
        }

        $stats = $this->statisticsService->getAdminDashboard();
        return $this->successResponse($stats, 'Data dashboard admin berhasil diambil');
    }

    /**
     * Officer (Petugas) Dashboard.
     */
    public function petugas(Request $request): JsonResponse
    {
        if ($request->user()->role !== 'petugas') {
            return $this->errorResponse('Tidak memiliki akses (role)', 403);
        }

        $stats = $this->statisticsService->getPetugasDashboard($request->user());
        return $this->successResponse($stats, 'Data dashboard petugas berhasil diambil');
    }

    /**
     * Student (Mahasiswa) Dashboard.
     */
    public function mahasiswa(Request $request): JsonResponse
    {
        if ($request->user()->role !== 'mahasiswa') {
            return $this->errorResponse('Tidak memiliki akses (role)', 403);
        }

        $stats = $this->statisticsService->getMahasiswaDashboard($request->user());
        return $this->successResponse($stats, 'Data dashboard mahasiswa berhasil diambil');
    }

    /**
     * Lecturer (Dosen) Dashboard.
     */
    public function dosen(Request $request): JsonResponse
    {
        if ($request->user()->role !== 'dosen') {
            return $this->errorResponse('Tidak memiliki akses (role)', 403);
        }

        $stats = $this->statisticsService->getDosenDashboard($request->user());
        return $this->successResponse($stats, 'Data dashboard dosen berhasil diambil');
    }
}
