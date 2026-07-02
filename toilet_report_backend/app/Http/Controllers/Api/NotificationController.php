<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\NotificationResource;
use App\Models\Notification;
use App\Traits\BaseResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class NotificationController extends Controller
{
    use BaseResponse;

    /**
     * List notifications for the authenticated user.
     */
    public function index(Request $request): JsonResponse
    {
        $user = $request->user();
        $notifications = Notification::with('report.toilet')
            ->where('user_id', $user->id)
            ->latest()
            ->paginate($request->get('per_page', 15));

        return $this->successResponse(
            NotificationResource::collection($notifications),
            'Notifikasi berhasil diambil',
            200,
            [
                'current_page' => $notifications->currentPage(),
                'per_page' => $notifications->perPage(),
                'total' => $notifications->total(),
            ]
        );
    }

    /**
     * Get the count of unread notifications.
     */
    public function unreadCount(Request $request): JsonResponse
    {
        $count = Notification::where('user_id', $request->user()->id)
            ->where('is_read', false)
            ->count();

        return $this->successResponse(['unread_count' => $count], 'Jumlah notifikasi belum dibaca');
    }

    /**
     * Mark a specific notification as read.
     */
    public function read(Request $request, Notification $notification): JsonResponse
    {
        if ($notification->user_id !== $request->user()->id) {
            return $this->errorResponse('Tidak memiliki akses ke notifikasi ini', 403);
        }

        $notification->update([
            'is_read' => true,
            'read_at' => now(),
        ]);

        return $this->successResponse(new NotificationResource($notification), 'Notifikasi ditandai dibaca');
    }

    /**
     * Mark all user's notifications as read.
     */
    public function readAll(Request $request): JsonResponse
    {
        Notification::where('user_id', $request->user()->id)
            ->where('is_read', false)
            ->update([
                'is_read' => true,
                'read_at' => now(),
            ]);

        return $this->successResponse(null, 'Semua notifikasi ditandai dibaca');
    }

    /**
     * Delete a notification.
     */
    public function destroy(Request $request, Notification $notification): JsonResponse
    {
        if ($notification->user_id !== $request->user()->id) {
            return $this->errorResponse('Tidak memiliki akses ke notifikasi ini', 403);
        }

        $notification->delete();

        return $this->successResponse(null, 'Notifikasi berhasil dihapus');
    }
}
