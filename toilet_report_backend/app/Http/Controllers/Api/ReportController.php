<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\ReportResource;
use App\Models\Report;
use App\Services\ReportService;
use App\Traits\BaseResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Gate;

class ReportController extends Controller
{
    use BaseResponse;

    protected $reportService;

    public function __construct(ReportService $reportService)
    {
        $this->reportService = $reportService;
    }

    /**
     * List all reports with filters.
     */
    public function index(Request $request): JsonResponse
    {
        $user = auth()->user();
        $query = Report::with(['user', 'toilet', 'category', 'handler', 'photos']);

        if (in_array($user->role, ['mahasiswa', 'dosen'])) {
            $query->where('user_id', $user->id);
        }

        if ($request->has('status')) {
            $query->where('status', $request->status);
        }

        if ($request->has('priority')) {
            $query->where('priority', $request->priority);
        }

        if ($request->has('toilet_id')) {
            $query->where('toilet_id', $request->toilet_id);
        }

        if ($request->has('category_id')) {
            $query->where('category_id', $request->category_id);
        }

        if ($request->has('search')) {
            $search = $request->search;
            $query->where(function ($q) use ($search) {
                $q->where('report_code', 'like', "%{$search}%")
                  ->orWhere('title', 'like', "%{$search}%")
                  ->orWhere('description', 'like', "%{$search}%");
            });
        }

        $reports = $query->latest()->paginate($request->get('per_page', 15));

        return $this->successResponse(
            ReportResource::collection($reports),
            'Data laporan berhasil diambil',
            200,
            [
                'current_page' => $reports->currentPage(),
                'per_page' => $reports->perPage(),
                'total' => $reports->total(),
            ]
        );
    }

    /**
     * Create a new report.
     */
    public function store(Request $request): JsonResponse
    {
        Gate::authorize('create', Report::class);

        $request->validate([
            'toilet_id' => ['required', 'exists:toilets,id'],
            'category_id' => ['required', 'exists:damage_categories,id'],
            'title' => ['required', 'string', 'max:255'],
            'description' => ['required', 'string', 'min:20'],
            'priority' => ['required', 'in:rendah,sedang,tinggi'],
            'photos' => ['nullable', 'array', 'max:5'],
            'photos.*' => ['image', 'mimes:jpg,png,jpeg', 'max:5120'],
        ]);

        $report = $this->reportService->createReport($request->user(), $request->all());

        return $this->successResponse(
            new ReportResource($report->load(['user', 'toilet', 'category', 'photos'])),
            'Laporan berhasil dibuat',
            201
        );
    }

    /**
     * Show report details.
     */
    public function show(Report $report): JsonResponse
    {
        Gate::authorize('view', $report);

        return $this->successResponse(
            new ReportResource($report->load(['user', 'toilet', 'category', 'handler', 'photos'])),
            'Detail laporan berhasil diambil'
        );
    }

    /**
     * Update report status (admin or petugas only).
     */
    public function updateStatus(Request $request, Report $report): JsonResponse
    {
        Gate::authorize('updateStatus', $report);

        $request->validate([
            'status' => ['required', 'in:pending,diproses,selesai,ditolak'],
            'handler_notes' => ['required_if:status,selesai', 'nullable', 'string'],
            'rejection_reason' => ['required_if:status,ditolak', 'nullable', 'string'],
            'photo' => ['nullable', 'image', 'mimes:jpg,jpeg,png', 'max:5120'],
        ]);

        $user = $request->user();

        if ($user->role === 'petugas' && $report->handled_by && $report->handled_by !== $user->id) {
            return $this->errorResponse('Laporan ini sedang ditangani oleh petugas lain', 403);
        }

        $report = $this->reportService->updateStatus($report, $user, $request->all());

        return $this->successResponse(
            new ReportResource($report->load(['user', 'toilet', 'category', 'handler', 'photos'])),
            'Status laporan berhasil diperbarui'
        );
    }

    /**
     * Delete a report.
     */
    public function destroy(Report $report): JsonResponse
    {
        Gate::authorize('delete', $report);

        $report->delete();

        return $this->successResponse(null, 'Laporan berhasil dihapus');
    }

    /**
     * List reports submitted by the active user.
     */
    public function my(Request $request): JsonResponse
    {
        $user = $request->user();
        $reports = Report::with(['user', 'toilet', 'category', 'handler', 'photos'])
            ->where('user_id', $user->id)
            ->latest()
            ->paginate($request->get('per_page', 15));

        return $this->successResponse(
            ReportResource::collection($reports),
            'Laporan saya berhasil diambil',
            200,
            [
                'current_page' => $reports->currentPage(),
                'per_page' => $reports->perPage(),
                'total' => $reports->total(),
            ]
        );
    }

    /**
     * List completed/historical reports of the active user.
     */
    public function history(Request $request): JsonResponse
    {
        $user = $request->user();
        $reports = Report::with(['user', 'toilet', 'category', 'handler', 'photos'])
            ->where('user_id', $user->id)
            ->whereIn('status', ['selesai', 'ditolak'])
            ->latest()
            ->paginate($request->get('per_page', 15));

        return $this->successResponse(
            ReportResource::collection($reports),
            'Riwayat laporan berhasil diambil',
            200,
            [
                'current_page' => $reports->currentPage(),
                'per_page' => $reports->perPage(),
                'total' => $reports->total(),
            ]
        );
    }
}
