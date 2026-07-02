<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\ToiletResource;
use App\Http\Resources\ReportResource;
use App\Models\Toilet;
use App\Services\FileUploadService;
use App\Traits\BaseResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Gate;

class ToiletController extends Controller
{
    use BaseResponse;

    protected $fileUploadService;

    public function __construct(FileUploadService $fileUploadService)
    {
        $this->fileUploadService = $fileUploadService;
    }

    /**
     * List toilets with search and filtering.
     */
    public function index(Request $request): JsonResponse
    {
        $query = Toilet::query();

        if ($request->has('search')) {
            $search = $request->search;
            $query->where(function ($q) use ($search) {
                $q->where('name', 'like', "%{$search}%")
                  ->orWhere('building', 'like', "%{$search}%")
                  ->orWhere('floor', 'like', "%{$search}%");
            });
        }

        if ($request->has('building')) {
            $query->where('building', $request->building);
        }

        if ($request->has('condition')) {
            $query->where('condition', $request->condition);
        }

        if ($request->has('status')) {
            $query->where('status', $request->status);
        }

        if ($request->has('type')) {
            $query->where('type', $request->type);
        }

        $toilets = $query->paginate($request->get('per_page', 15));

        return $this->successResponse(
            ToiletResource::collection($toilets),
            'Data toilet berhasil diambil',
            200,
            [
                'current_page' => $toilets->currentPage(),
                'per_page' => $toilets->perPage(),
                'total' => $toilets->total(),
            ]
        );
    }

    /**
     * Show detailed toilet information.
     */
    public function show(Toilet $toilet): JsonResponse
    {
        return $this->successResponse(new ToiletResource($toilet), 'Detail toilet berhasil diambil');
    }

    /**
     * Create a new toilet.
     */
    public function store(Request $request): JsonResponse
    {
        Gate::authorize('create', Toilet::class);

        $request->validate([
            'name' => ['required', 'string', 'max:255'],
            'building' => ['required', 'string', 'max:255'],
            'floor' => ['required', 'string', 'max:10'],
            'toilet_number' => ['nullable', 'string', 'max:20'],
            'type' => ['required', 'in:pria,wanita,umum'],
            'condition' => ['required', 'in:baik,rusak_ringan,rusak_berat'],
            'status' => ['required', 'in:aktif,nonaktif,dalam_perbaikan'],
            'description' => ['nullable', 'string'],
            'latitude' => ['nullable', 'numeric'],
            'longitude' => ['nullable', 'numeric'],
            'photo' => ['nullable', 'image', 'mimes:jpg,jpeg,png', 'max:5120'],
        ]);

        $data = $request->except('photo');

        if ($request->file('photo')) {
            $data['photo'] = $this->fileUploadService->uploadImage($request->file('photo'), 'toilets');
        }

        $toilet = Toilet::create($data);

        return $this->successResponse(new ToiletResource($toilet), 'Toilet berhasil ditambahkan', 201);
    }

    /**
     * Update an existing toilet's general information.
     */
    public function update(Request $request, Toilet $toilet): JsonResponse
    {
        Gate::authorize('update', $toilet);

        $request->validate([
            'name' => ['sometimes', 'required', 'string', 'max:255'],
            'building' => ['sometimes', 'required', 'string', 'max:255'],
            'floor' => ['sometimes', 'required', 'string', 'max:10'],
            'toilet_number' => ['nullable', 'string', 'max:20'],
            'type' => ['sometimes', 'required', 'in:pria,wanita,umum'],
            'condition' => ['sometimes', 'required', 'in:baik,rusak_ringan,rusak_berat'],
            'status' => ['sometimes', 'required', 'in:aktif,nonaktif,dalam_perbaikan'],
            'description' => ['nullable', 'string'],
            'latitude' => ['nullable', 'numeric'],
            'longitude' => ['nullable', 'numeric'],
            'photo' => ['nullable', 'image', 'mimes:jpg,jpeg,png', 'max:5120'],
        ]);

        $data = $request->except('photo');

        if ($request->file('photo')) {
            $data['photo'] = $this->fileUploadService->uploadImage($request->file('photo'), 'toilets');
        }

        $toilet->update($data);

        return $this->successResponse(new ToiletResource($toilet), 'Data toilet berhasil diperbarui');
    }

    /**
     * Delete a toilet.
     */
    public function destroy(Toilet $toilet): JsonResponse
    {
        Gate::authorize('delete', $toilet);

        $toilet->delete();

        return $this->successResponse(null, 'Toilet berhasil dihapus');
    }

    /**
     * Upload photo specifically for a toilet.
     */
    public function uploadPhoto(Request $request, Toilet $toilet): JsonResponse
    {
        Gate::authorize('update', $toilet);

        $request->validate([
            'photo' => ['required', 'image', 'mimes:jpg,jpeg,png', 'max:5120'],
        ]);

        if ($request->file('photo')) {
            $path = $this->fileUploadService->uploadImage($request->file('photo'), 'toilets');
            $toilet->update(['photo' => $path]);
        }

        return $this->successResponse(new ToiletResource($toilet), 'Foto toilet berhasil diupload');
    }

    /**
     * List all reports associated with a specific toilet.
     */
    public function reports(Toilet $toilet): JsonResponse
    {
        if (!in_array(auth()->user()->role, ['admin', 'petugas'])) {
            return $this->errorResponse('Tidak memiliki akses (role)', 403);
        }

        $reports = $toilet->reports()->with(['user', 'category', 'handler', 'photos'])->latest()->get();

        return $this->successResponse(ReportResource::collection($reports), 'List laporan toilet berhasil diambil');
    }

    /**
     * Update toilet condition.
     */
    public function updateCondition(Request $request, Toilet $toilet): JsonResponse
    {
        Gate::authorize('updateCondition', $toilet);

        $request->validate([
            'condition' => ['required', 'in:baik,rusak_ringan,rusak_berat'],
            'status' => ['sometimes', 'required', 'in:aktif,nonaktif,dalam_perbaikan'],
        ]);

        $toilet->condition = $request->condition;
        if ($request->has('status')) {
            $toilet->status = $request->status;
        }
        $toilet->save();

        return $this->successResponse(new ToiletResource($toilet), 'Kondisi toilet berhasil diperbarui');
    }
}
