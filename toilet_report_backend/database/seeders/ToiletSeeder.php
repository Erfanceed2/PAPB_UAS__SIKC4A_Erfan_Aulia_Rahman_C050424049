<?php

namespace Database\Seeders;

use App\Models\Toilet;
use Illuminate\Database\Seeder;

class ToiletSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        $toilets = [
            [
                'name' => 'Toilet Lantai 1 Gedung A (Pria)',
                'building' => 'Gedung A',
                'floor' => '1',
                'toilet_number' => 'A-101',
                'type' => 'pria',
                'condition' => 'baik',
                'status' => 'aktif',
                'description' => 'Toilet pria utama di Gedung A dekat lobby.',
                'latitude' => -6.200000,
                'longitude' => 106.816666,
            ],
            [
                'name' => 'Toilet Lantai 1 Gedung A (Wanita)',
                'building' => 'Gedung A',
                'floor' => '1',
                'toilet_number' => 'A-102',
                'type' => 'wanita',
                'condition' => 'baik',
                'status' => 'aktif',
                'description' => 'Toilet wanita utama di Gedung A dekat lobby.',
                'latitude' => -6.200100,
                'longitude' => 106.816766,
            ],
            [
                'name' => 'Toilet Lantai 2 Gedung B (Umum)',
                'building' => 'Gedung B',
                'floor' => '2',
                'toilet_number' => 'B-203',
                'type' => 'umum',
                'condition' => 'rusak_ringan',
                'status' => 'aktif',
                'description' => 'Toilet unisex / umum di Gedung B Lantai 2.',
                'latitude' => -6.201000,
                'longitude' => 106.817000,
            ],
            [
                'name' => 'Toilet Lantai 3 Gedung C (Pria)',
                'building' => 'Gedung C',
                'floor' => '3',
                'toilet_number' => 'C-301',
                'type' => 'pria',
                'condition' => 'rusak_berat',
                'status' => 'dalam_perbaikan',
                'description' => 'Toilet pria di Gedung C Lantai 3, sedang dalam pengerjaan pipa bocor.',
                'latitude' => -6.202500,
                'longitude' => 106.818500,
            ],
        ];

        foreach ($toilets as $toilet) {
            Toilet::updateOrCreate(['name' => $toilet['name']], $toilet);
        }
    }
}
