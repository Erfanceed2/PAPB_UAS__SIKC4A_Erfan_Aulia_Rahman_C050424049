<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\CategoryResource;
use App\Models\DamageCategory;
use App\Traits\BaseResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class CategoryController extends Controller
{
    use BaseResponse;

    /**
     * List all damage categories.
     */
    public function index(Request $request): JsonResponse
    {
        $query = DamageCategory::query();
        
        if ($request->has('active_only')) {
            $query->where('is_active', true);
        }

        $categories = $query->get();

        return $this->successResponse(CategoryResource::collection($categories), 'Data kategori berhasil diambil');
    }

    /**
     * Create a new category.
     */
    public function store(Request $request): JsonResponse
    {
        if (auth()->user()->role !== 'admin') {
            return $this->errorResponse('Tidak memiliki akses (role)', 403);
        }

        $request->validate([
            'name' => ['required', 'string', 'max:255', 'unique:damage_categories,name'],
            'description' => ['nullable', 'string'],
            'icon' => ['nullable', 'string', 'max:100'],
            'is_active' => ['sometimes', 'boolean'],
        ]);

        $category = DamageCategory::create($request->all());

        return $this->successResponse(new CategoryResource($category), 'Kategori berhasil ditambahkan', 201);
    }

    /**
     * Update category.
     */
    public function update(Request $request, DamageCategory $category): JsonResponse
    {
        if (auth()->user()->role !== 'admin') {
            return $this->errorResponse('Tidak memiliki akses (role)', 403);
        }

        $request->validate([
            'name' => ['sometimes', 'required', 'string', 'max:255', 'unique:damage_categories,name,' . $category->id],
            'description' => ['nullable', 'string'],
            'icon' => ['nullable', 'string', 'max:100'],
            'is_active' => ['sometimes', 'boolean'],
        ]);

        $category->update($request->all());

        return $this->successResponse(new CategoryResource($category), 'Kategori berhasil diperbarui');
    }

    /**
     * Delete category.
     */
    public function destroy(DamageCategory $category): JsonResponse
    {
        if (auth()->user()->role !== 'admin') {
            return $this->errorResponse('Tidak memiliki akses (role)', 403);
        }

        $category->delete();

        return $this->successResponse(null, 'Kategori berhasil dihapus');
    }
}
