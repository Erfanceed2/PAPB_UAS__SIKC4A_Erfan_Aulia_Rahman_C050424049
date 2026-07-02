<?php

namespace App\Services;

use App\Models\Notification;
use App\Models\User;
use App\Jobs\SendFcmNotification;

class NotificationService
{
    /**
     * Send notification to a specific user.
     */
    public function send(User $user, string $type, string $title, string $message, ?int $reportId = null): Notification
    {
        $notification = Notification::create([
            'user_id' => $user->id,
            'report_id' => $reportId,
            'type' => $type,
            'title' => $title,
            'message' => $message,
            'is_read' => false,
            'created_at' => now(),
        ]);

        if ($user->fcm_token) {
            SendFcmNotification::dispatch(
                $user->fcm_token,
                $title,
                $message,
                [
                    'notification_id' => (string) $notification->id,
                    'report_id' => (string) $reportId,
                    'type' => $type,
                ]
            );
        }

        return $notification;
    }

    /**
     * Notify all officers (petugas) when a new report is created.
     */
    public function notifyOfficers(string $title, string $message, int $reportId): void
    {
        $officers = User::where('role', 'petugas')->where('is_active', true)->get();
        foreach ($officers as $officer) {
            $this->send($officer, 'report_created', $title, $message, $reportId);
        }
    }

    /**
     * Notify all admins when a high-priority report is created.
     */
    public function notifyAdmins(string $title, string $message, int $reportId): void
    {
        $admins = User::where('role', 'admin')->where('is_active', true)->get();
        foreach ($admins as $admin) {
            $this->send($admin, 'high_priority_report', $title, $message, $reportId);
        }
    }
}
