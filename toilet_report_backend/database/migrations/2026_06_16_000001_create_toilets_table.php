<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::create('toilets', function (Blueprint $table) {
            $table->id();
            $table->string('name');
            $table->string('building');
            $table->string('floor', 10);
            $table->string('toilet_number', 20)->nullable();
            $table->enum('type', ['pria', 'wanita', 'umum']);
            $table->enum('condition', ['baik', 'rusak_ringan', 'rusak_berat']);
            $table->enum('status', ['aktif', 'nonaktif', 'dalam_perbaikan']);
            $table->text('description')->nullable();
            $table->string('photo', 255)->nullable();
            $table->decimal('latitude', 10, 8)->nullable();
            $table->decimal('longitude', 11, 8)->nullable();
            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('toilets');
    }
};
