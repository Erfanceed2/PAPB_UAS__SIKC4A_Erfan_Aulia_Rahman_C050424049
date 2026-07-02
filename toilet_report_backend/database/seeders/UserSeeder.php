<?php

namespace Database\Seeders;

use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class UserSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        $users = [
            [
                'name' => 'Administrator Utama',
                'email' => 'admin@kampus.ac.id',
                'password' => Hash::make('Admin@123'),
                'role' => 'admin',
                'nim_nip' => '197001012025011001',
                'phone' => '081234567890',
                'is_active' => true,
            ],
            [
                'name' => 'Petugas Toilet Kebersihan',
                'email' => 'petugas@kampus.ac.id',
                'password' => Hash::make('Petugas@123'),
                'role' => 'petugas',
                'nim_nip' => '198501012025012002',
                'phone' => '081234567891',
                'is_active' => true,
            ],
            [
                'name' => 'Erfan Aulia Rahman',
                'email' => 'erfan@kampus.ac.id',
                'password' => Hash::make('Mahasiswa@123'),
                'role' => 'mahasiswa',
                'nim_nip' => 'c050424049',
                'phone' => '081234567892',
                'is_active' => true,
            ],
            [
                'name' => 'Dosen Kampus',
                'email' => 'dosen@kampus.ac.id',
                'password' => Hash::make('Dosen@123'),
                'role' => 'dosen',
                'nim_nip' => '197501012025011003',
                'phone' => '081234567893',
                'is_active' => true,
            ],
        ];

        foreach ($users as $user) {
            User::updateOrCreate(['email' => $user['email']], $user);
        }
    }
}
