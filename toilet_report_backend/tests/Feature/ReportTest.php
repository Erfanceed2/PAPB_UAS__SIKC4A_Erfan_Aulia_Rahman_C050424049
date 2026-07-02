<?php

namespace Tests\Feature;

use App\Models\DamageCategory;
use App\Models\Report;
use App\Models\Toilet;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class ReportTest extends TestCase
{
    use RefreshDatabase;

    protected $mahasiswa;
    protected $petugas;
    protected $admin;
    protected $toilet;
    protected $category;

    protected function setUp(): void
    {
        parent::setUp();

        $this->mahasiswa = User::create([
            'name' => 'Erfan Aulia Rahman',
            'email' => 'erfan@kampus.ac.id',
            'password' => bcrypt('Password@123'),
            'role' => 'mahasiswa',
            'is_active' => true,
        ]);

        $this->petugas = User::create([
            'name' => 'Petugas Test',
            'email' => 'petugas@kampus.ac.id',
            'password' => bcrypt('Password@123'),
            'role' => 'petugas',
            'is_active' => true,
        ]);

        $this->admin = User::create([
            'name' => 'Admin Test',
            'email' => 'admin@kampus.ac.id',
            'password' => bcrypt('Password@123'),
            'role' => 'admin',
            'is_active' => true,
        ]);

        $this->toilet = Toilet::create([
            'name' => 'Toilet 1',
            'building' => 'Gedung A',
            'floor' => '1',
            'type' => 'pria',
            'condition' => 'baik',
            'status' => 'aktif',
        ]);

        $this->category = DamageCategory::create([
            'name' => 'Kran Bocor',
            'is_active' => true,
        ]);
    }

    public function test_mahasiswa_can_create_report()
    {
        $response = $this->actingAs($this->mahasiswa, 'sanctum')->postJson('/api/v1/reports', [
            'toilet_id' => $this->toilet->id,
            'category_id' => $this->category->id,
            'title' => 'Kran Air Patah',
            'description' => 'Kran air patah di wastafel sebelah kanan toilet pria lantainya jadi licin dan becek.',
            'priority' => 'sedang',
        ]);

        $response->assertStatus(201)
            ->assertJson([
                'success' => true,
                'message' => 'Laporan berhasil dibuat',
            ]);

        $this->assertDatabaseHas('reports', [
            'title' => 'Kran Air Patah',
            'user_id' => $this->mahasiswa->id,
        ]);

        $report = Report::first();
        $this->assertMatchesRegularExpression('/^RPT-\d{8}-\d{4}$/', $report->report_code);
    }

    public function test_admin_cannot_create_report()
    {
        $response = $this->actingAs($this->admin, 'sanctum')->postJson('/api/v1/reports', [
            'toilet_id' => $this->toilet->id,
            'category_id' => $this->category->id,
            'title' => 'Kran Air Patah',
            'description' => 'Kran air patah di wastafel sebelah kanan toilet pria lantainya jadi licin dan becek.',
            'priority' => 'sedang',
        ]);

        $response->assertStatus(403);
    }

    public function test_petugas_can_update_report_status()
    {
        $report = Report::create([
            'report_code' => 'RPT-20260616-0001',
            'user_id' => $this->mahasiswa->id,
            'toilet_id' => $this->toilet->id,
            'category_id' => $this->category->id,
            'title' => 'Kran Air Patah',
            'description' => 'Kran air patah di wastafel sebelah kanan toilet pria.',
            'priority' => 'sedang',
            'status' => 'pending',
        ]);

        $response = $this->actingAs($this->petugas, 'sanctum')->patchJson("/api/v1/reports/{$report->id}/status", [
            'status' => 'diproses',
        ]);

        $response->assertStatus(200)
            ->assertJsonPath('data.status', 'diproses')
            ->assertJsonPath('data.handler.id', $this->petugas->id);

        $this->assertEquals('dalam_perbaikan', $this->toilet->fresh()->status);

        $response = $this->actingAs($this->petugas, 'sanctum')->patchJson("/api/v1/reports/{$report->id}/status", [
            'status' => 'selesai',
            'handler_notes' => 'Kran air sudah diganti dengan kran kuningan baru.',
        ]);

        $response->assertStatus(200)
            ->assertJsonPath('data.status', 'selesai')
            ->assertJsonPath('data.handler_notes', 'Kran air sudah diganti dengan kran kuningan baru.');

        $this->assertEquals('baik', $this->toilet->fresh()->condition);
        $this->assertEquals('aktif', $this->toilet->fresh()->status);
    }

    public function test_unassigned_petugas_cannot_update_other_assigned_report()
    {
        $otherPetugas = User::create([
            'name' => 'Other Officer',
            'email' => 'other@kampus.ac.id',
            'password' => bcrypt('Password@123'),
            'role' => 'petugas',
            'is_active' => true,
        ]);

        $report = Report::create([
            'report_code' => 'RPT-20260616-0001',
            'user_id' => $this->mahasiswa->id,
            'toilet_id' => $this->toilet->id,
            'category_id' => $this->category->id,
            'title' => 'Kran Air Patah',
            'description' => 'Kran air patah di wastafel sebelah kanan toilet pria.',
            'priority' => 'sedang',
            'status' => 'diproses',
            'handled_by' => $this->petugas->id,
        ]);

        $response = $this->actingAs($otherPetugas, 'sanctum')->patchJson("/api/v1/reports/{$report->id}/status", [
            'status' => 'selesai',
            'handler_notes' => 'Done',
        ]);

        $response->assertStatus(403)
            ->assertJson([
                'success' => false,
                'message' => 'Laporan ini sedang ditangani oleh petugas lain',
            ]);
    }
}
