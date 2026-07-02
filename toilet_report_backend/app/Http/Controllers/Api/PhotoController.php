<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Report;
use App\Models\ReportPhoto;
use App\Services\FileUploadService;
use App\Traits\BaseResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;

class PhotoController extends Controller
{
    use BaseResponse;

    protected $fileUploadService;

    public function __construct(FileUploadService $fileUploadService)
    {
        $this->fileUploadService = $fileUploadService;
    }

    /**
     * Upload photo for a report.
     */
    public function upload(Request $request, Report $report): JsonResponse
    {
        $user = $request->user();

        if (!in_array($user->role, ['admin', 'petugas']) && $report->user_id !== $user->id) {
            return $this->errorResponse('Tidak memiliki akses ke laporan ini', 403);
        }

        $request->validate([
            'photo' => ['required', 'image', 'mimes:jpg,png,jpeg', 'max:5120'],
            'photo_type' => ['required', 'in:before,after'],
        ]);

        if ($report->photos()->count() >= 5) {
            return $this->errorResponse('Laporan sudah memiliki jumlah foto maksimal (5 foto)', 400);
        }

        if ($request->file('photo')) {
            $path = $this->fileUploadService->uploadImage($request->file('photo'), "reports/{$report->id}");
            
            $photo = ReportPhoto::create([
                'report_id' => $report->id,
                'photo_path' => $path,
                'photo_type' => $request->photo_type,
                'uploaded_by' => $user->id,
                'created_at' => now(),
            ]);

            return $this->successResponse([
                'id' => $photo->id,
                'photo_url' => url('api/v1/images/' . $photo->photo_path),
                'photo_type' => $photo->photo_type,
                'uploaded_by' => $photo->uploaded_by,
                'created_at' => $photo->created_at?->toDateTimeString(),
            ], 'Foto berhasil diupload', 201);
        }

        return $this->errorResponse('Gagal mengupload foto', 400);
    }

    /**
     * List all photos of a report.
     */
    public function index(Request $request, Report $report): JsonResponse
    {
        $user = $request->user();

        if (!in_array($user->role, ['admin', 'petugas']) && $report->user_id !== $user->id) {
            return $this->errorResponse('Tidak memiliki akses ke laporan ini', 403);
        }

        $photos = $report->photos;

        $formatted = $photos->map(function ($photo) {
            return [
                'id' => $photo->id,
                'photo_url' => url('api/v1/images/' . $photo->photo_path),
                'photo_type' => $photo->photo_type,
                'uploaded_by' => $photo->uploaded_by,
                'created_at' => $photo->created_at?->toDateTimeString(),
            ];
        });

        return $this->successResponse($formatted, 'List foto laporan berhasil diambil');
    }

    /**
     * Serve static files with CORS headers.
     */
    public function serveFile(string $path)
    {
        if (!Storage::disk('public')->exists($path)) {
            abort(404);
        }

        $file = Storage::disk('public')->get($path);
        $type = Storage::disk('public')->mimeType($path);

        return response($file, 200)
            ->header('Content-Type', $type)
            ->header('Access-Control-Allow-Origin', '*')
            ->header('Access-Control-Allow-Methods', 'GET, OPTIONS')
            ->header('Access-Control-Allow-Headers', 'Origin, Content-Type, Accept, Authorization');
    }
}
