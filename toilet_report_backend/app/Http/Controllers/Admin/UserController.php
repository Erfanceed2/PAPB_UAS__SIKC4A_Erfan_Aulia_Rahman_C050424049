<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Http\Resources\UserResource;
use App\Models\User;
use App\Traits\BaseResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\Rules\Password;

class UserController extends Controller
{
    use BaseResponse;

    /**
     * List all users.
     */
    public function index(Request $request): JsonResponse
    {
        $query = User::query();

        if ($request->has('search')) {
            $search = $request->search;
            $query->where(function ($q) use ($search) {
                $q->where('name', 'like', "%{$search}%")
                  ->orWhere('email', 'like', "%{$search}%")
                  ->orWhere('nim_nip', 'like', "%{$search}%");
            });
        }

        $users = $query->paginate($request->get('per_page', 15));

        return $this->successResponse(
            UserResource::collection($users),
            'Data pengguna berhasil diambil',
            200,
            [
                'current_page' => $users->currentPage(),
                'per_page' => $users->perPage(),
                'total' => $users->total(),
            ]
        );
    }

    /**
     * Create a new user.
     */
    public function store(Request $request): JsonResponse
    {
        $request->validate([
            'name' => ['required', 'string', 'max:255'],
            'email' => ['required', 'string', 'email', 'max:255', 'unique:users'],
            'password' => ['required', Password::min(8)],
            'role' => ['required', 'in:admin,petugas,mahasiswa,dosen'],
            'nim_nip' => ['required_if:role,mahasiswa,dosen', 'nullable', 'string', 'max:50'],
            'phone' => ['nullable', 'string', 'max:20'],
        ]);

        $user = User::create([
            'name' => $request->name,
            'email' => $request->email,
            'password' => Hash::make($request->password),
            'role' => $request->role,
            'nim_nip' => $request->nim_nip,
            'phone' => $request->phone,
            'is_active' => true,
        ]);

        return $this->successResponse(new UserResource($user), 'Pengguna berhasil ditambahkan', 201);
    }

    /**
     * Detail of a user.
     */
    public function show(User $user): JsonResponse
    {
        return $this->successResponse(new UserResource($user), 'Detail pengguna berhasil diambil');
    }

    /**
     * Update a user's details.
     */
    public function update(Request $request, User $user): JsonResponse
    {
        $request->validate([
            'name' => ['sometimes', 'required', 'string', 'max:255'],
            'email' => ['sometimes', 'required', 'string', 'email', 'max:255', 'unique:users,email,' . $user->id],
            'password' => ['nullable', Password::min(8)],
            'role' => ['sometimes', 'required', 'in:admin,petugas,mahasiswa,dosen'],
            'nim_nip' => ['sometimes', 'required_if:role,mahasiswa,dosen', 'nullable', 'string', 'max:50'],
            'phone' => ['nullable', 'string', 'max:20'],
            'is_active' => ['sometimes', 'boolean'],
        ]);

        $data = $request->except('password');
        if ($request->filled('password')) {
            $data['password'] = Hash::make($request->password);
        }

        $user->update($data);

        return $this->successResponse(new UserResource($user), 'Data pengguna berhasil diperbarui');
    }

    /**
     * Delete a user.
     */
    public function destroy(User $user): JsonResponse
    {
        if (auth()->id() === $user->id) {
            return $this->errorResponse('Tidak dapat menghapus akun sendiri', 400);
        }

        $user->delete();

        return $this->successResponse(null, 'Pengguna berhasil dihapus');
    }

    /**
     * Toggle active/inactive status of a user's account.
     */
    public function toggleActive(User $user): JsonResponse
    {
        if (auth()->id() === $user->id) {
            return $this->errorResponse('Tidak dapat menonaktifkan akun sendiri', 400);
        }

        $user->is_active = !$user->is_active;
        $user->save();

        $statusStr = $user->is_active ? 'diaktifkan' : 'dinonaktifkan';

        return $this->successResponse(new UserResource($user), "Akun pengguna berhasil {$statusStr}");
    }

    /**
     * Filter users by role.
     */
    public function byRole(string $role): JsonResponse
    {
        if (!in_array($role, ['admin', 'petugas', 'mahasiswa', 'dosen'])) {
            return $this->errorResponse('Role tidak valid', 400);
        }

        $users = User::where('role', $role)->get();

        return $this->successResponse(UserResource::collection($users), 'Data pengguna berhasil diambil');
    }
}
