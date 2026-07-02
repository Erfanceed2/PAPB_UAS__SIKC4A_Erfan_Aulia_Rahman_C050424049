<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Hash;
use Tests\TestCase;

class AuthTest extends TestCase
{
    use RefreshDatabase;

    public function test_user_can_register()
    {
        $response = $this->postJson('/api/v1/auth/register', [
            'name' => 'John Doe',
            'email' => 'john@kampus.ac.id',
            'password' => 'Password@123',
            'password_confirmation' => 'Password@123',
            'role' => 'mahasiswa',
            'nim_nip' => '123456',
            'phone' => '0812345678',
        ]);

        $response->assertStatus(201)
            ->assertJson([
                'success' => true,
                'message' => 'Registrasi berhasil',
            ]);

        $this->assertDatabaseHas('users', [
            'email' => 'john@kampus.ac.id',
            'role' => 'mahasiswa',
        ]);
    }

    public function test_user_can_login()
    {
        $user = User::create([
            'name' => 'Alice Smith',
            'email' => 'alice@kampus.ac.id',
            'password' => Hash::make('Password@123'),
            'role' => 'petugas',
            'nim_nip' => '654321',
            'is_active' => true,
        ]);

        $response = $this->postJson('/api/v1/auth/login', [
            'email' => 'alice@kampus.ac.id',
            'password' => 'Password@123',
        ]);

        $response->assertStatus(200)
            ->assertJson([
                'success' => true,
                'message' => 'Login berhasil',
            ])
            ->assertJsonStructure([
                'data' => [
                    'user',
                    'token',
                ]
            ]);
    }

    public function test_inactive_user_cannot_login()
    {
        $user = User::create([
            'name' => 'Suspended User',
            'email' => 'suspended@kampus.ac.id',
            'password' => Hash::make('Password@123'),
            'role' => 'mahasiswa',
            'is_active' => false,
        ]);

        $response = $this->postJson('/api/v1/auth/login', [
            'email' => 'suspended@kampus.ac.id',
            'password' => 'Password@123',
        ]);

        $response->assertStatus(403)
            ->assertJson([
                'success' => false,
                'message' => 'Akun Anda telah dinonaktifkan',
            ]);
    }

    public function test_authenticated_user_can_get_profile()
    {
        $user = User::create([
            'name' => 'Authenticated User',
            'email' => 'auth@kampus.ac.id',
            'password' => Hash::make('Password@123'),
            'role' => 'dosen',
            'is_active' => true,
        ]);

        $response = $this->actingAs($user, 'sanctum')->getJson('/api/v1/auth/me');

        $response->assertStatus(200)
            ->assertJson([
                'success' => true,
                'data' => [
                    'email' => 'auth@kampus.ac.id',
                    'role' => 'dosen',
                ]
            ]);
    }

    public function test_unauthenticated_user_cannot_access_protected_routes()
    {
        $response = $this->getJson('/api/v1/auth/me');

        $response->assertStatus(401)
            ->assertJson([
                'success' => false,
                'message' => 'Token tidak valid atau expired',
            ]);
    }
}
