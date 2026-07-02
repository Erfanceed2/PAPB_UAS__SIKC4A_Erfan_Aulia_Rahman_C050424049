<?php

namespace Database\Seeders;

use App\Models\DamageCategory;
use Illuminate\Database\Seeder;

class DamageCategorySeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        $categories = [
            [
                'name' => 'Kran Bocor',
                'description' => 'Kran air bocor atau tidak bisa ditutup rapat sehingga air terus mengalir.',
                'icon' => 'water_tap',
                'is_active' => true,
            ],
            [
                'name' => 'Wastafel Rusak',
                'description' => 'Mangkuk wastafel retak, saluran pembuangan wastafel tersumbat, atau tidak bisa mengeluarkan air.',
                'icon' => 'washbasin',
                'is_active' => true,
            ],
            [
                'name' => 'Pintu Rusak',
                'description' => 'Gagang pintu toilet rusak, pintu tidak bisa dikunci, atau engsel pintu lepas.',
                'icon' => 'door',
                'is_active' => true,
            ],
            [
                'name' => 'Toilet Tersumbat',
                'description' => 'Kloset tersumbat sehingga tidak bisa diflush atau air meluap.',
                'icon' => 'toilet_clog',
                'is_active' => true,
            ],
            [
                'name' => 'Bau Menyengat',
                'description' => 'Aroma tidak sedap yang mengganggu kenyamanan pengguna toilet.',
                'icon' => 'scent',
                'is_active' => true,
            ],
            [
                'name' => 'Lampu Mati',
                'description' => 'Penerangan di dalam ruang toilet redup atau mati total.',
                'icon' => 'lightbulb',
                'is_active' => true,
            ],
            [
                'name' => 'Lainnya',
                'description' => 'Kerusakan lainnya yang tidak tercakup dalam kategori di atas.',
                'icon' => 'more_horiz',
                'is_active' => true,
            ],
        ];

        foreach ($categories as $category) {
            DamageCategory::updateOrCreate(['name' => $category['name']], $category);
        }
    }
}
