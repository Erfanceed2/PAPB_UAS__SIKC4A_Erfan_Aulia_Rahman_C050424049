<?php

use App\Http\Controllers\Auth\AuthController;
use App\Http\Controllers\Api\ToiletController;
use App\Http\Controllers\Api\ReportController;
use App\Http\Controllers\Api\CategoryController;
use App\Http\Controllers\Api\NotificationController;
use App\Http\Controllers\Api\StatisticsController;
use App\Http\Controllers\Api\PhotoController;
use App\Http\Controllers\Admin\UserController;
use App\Http\Controllers\Admin\DashboardController;
use Illuminate\Support\Facades\Route;

Route::prefix('v1')->group(function () {
    // 3.1 Authentication (Public)
    Route::post('/auth/register', [AuthController::class, 'register']);
    Route::post('/auth/login', [AuthController::class, 'login']);
    Route::get('/images/{path}', [PhotoController::class, 'serveFile'])->where('path', '.*');

    // Protected routes (All authenticated roles)
    Route::middleware('auth:sanctum')->group(function () {
        // 3.1 Authentication (Protected)
        Route::post('/auth/logout', [AuthController::class, 'logout']);
        Route::get('/auth/me', [AuthController::class, 'me']);
        Route::put('/auth/profile', [AuthController::class, 'updateProfile']);
        Route::post('/auth/change-password', [AuthController::class, 'changePassword']);
        Route::post('/auth/avatar', [AuthController::class, 'uploadAvatar']);

        // 3.2 Toilet Management (Read/View for everyone)
        Route::get('/toilets', [ToiletController::class, 'index']);
        Route::get('/toilets/{toilet}', [ToiletController::class, 'show']);

        // 3.3 Damage Reports
        Route::get('/reports', [ReportController::class, 'index']);
        Route::get('/reports/my', [ReportController::class, 'my']);
        Route::get('/reports/history', [ReportController::class, 'history']);
        Route::get('/reports/export', [StatisticsController::class, 'export'])->middleware('role:admin');
        Route::get('/reports/{report}', [ReportController::class, 'show']);
        
        // Report Photos
        Route::post('/reports/{report}/photos', [PhotoController::class, 'upload']);
        Route::get('/reports/{report}/photos', [PhotoController::class, 'index']);

        // 3.4 Damage Categories (Read/View for everyone)
        Route::get('/categories', [CategoryController::class, 'index']);

        // 3.6 Notifications
        Route::get('/notifications', [NotificationController::class, 'index']);
        Route::get('/notifications/unread-count', [NotificationController::class, 'unreadCount']);
        Route::patch('/notifications/{notification}/read', [NotificationController::class, 'read']);
        Route::post('/notifications/read-all', [NotificationController::class, 'readAll']);
        Route::delete('/notifications/{notification}', [NotificationController::class, 'destroy']);

        // -------------------------------------------------------------
        // Role-based Restrictions
        // -------------------------------------------------------------

        // Mahasiswa & Dosen only (Buat Laporan)
        Route::middleware('role:mahasiswa|dosen')->group(function () {
            Route::post('/reports', [ReportController::class, 'store']);
        });

        // Petugas only dashboard
        Route::middleware('role:petugas')->group(function () {
            Route::get('/dashboard/petugas', [DashboardController::class, 'petugas']);
        });

        // Mahasiswa only dashboard
        Route::middleware('role:mahasiswa')->group(function () {
            Route::get('/dashboard/mahasiswa', [DashboardController::class, 'mahasiswa']);
        });

        // Dosen only dashboard
        Route::middleware('role:dosen')->group(function () {
            Route::get('/dashboard/dosen', [DashboardController::class, 'dosen']);
        });

        // Admin & Petugas (Kelola Laporan, Toilet Condition)
        Route::middleware('role:admin|petugas')->group(function () {
            Route::get('/toilets/{toilet}/reports', [ToiletController::class, 'reports']);
            Route::patch('/toilets/{toilet}/condition', [ToiletController::class, 'updateCondition']);
            Route::patch('/reports/{report}/status', [ReportController::class, 'updateStatus']);
        });

        // Admin only
        Route::middleware('role:admin')->group(function () {
            // Dashboard
            Route::get('/dashboard/admin', [DashboardController::class, 'admin']);

            // Toilet Write/CRUD
            Route::post('/toilets', [ToiletController::class, 'store']);
            Route::put('/toilets/{toilet}', [ToiletController::class, 'update']);
            Route::delete('/toilets/{toilet}', [ToiletController::class, 'destroy']);
            Route::post('/toilets/{toilet}/photo', [ToiletController::class, 'uploadPhoto']);

            // Report deletion
            Route::delete('/reports/{report}', [ReportController::class, 'destroy']);

            // Damage Category CRUD
            Route::post('/categories', [CategoryController::class, 'store']);
            Route::put('/categories/{category}', [CategoryController::class, 'update']);
            Route::delete('/categories/{category}', [CategoryController::class, 'destroy']);

            // User Management
            Route::get('/admin/users', [UserController::class, 'index']);
            Route::post('/admin/users', [UserController::class, 'store']);
            Route::get('/admin/users/{user}', [UserController::class, 'show']);
            Route::put('/admin/users/{user}', [UserController::class, 'update']);
            Route::delete('/admin/users/{user}', [UserController::class, 'destroy']);
            Route::patch('/admin/users/{user}/toggle', [UserController::class, 'toggleActive']);
            Route::get('/admin/users/by-role/{role}', [UserController::class, 'byRole']);

            // Admin Statistics & Reports export
            Route::get('/statistics/reports', [StatisticsController::class, 'reports']);
            Route::get('/statistics/toilets', [StatisticsController::class, 'toilets']);
            Route::get('/statistics/performance', [StatisticsController::class, 'performance']);
        });
    });
});
