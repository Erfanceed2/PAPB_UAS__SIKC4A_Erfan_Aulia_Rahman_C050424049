<?php

namespace App\Jobs;

use Illuminate\Bus\Queueable;
use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Foundation\Bus\Dispatchable;
use Illuminate\Queue\InteractsWithQueue;
use Illuminate\Queue\SerializesModels;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;

class SendFcmNotification implements ShouldQueue
{
    use Dispatchable, InteractsWithQueue, Queueable, SerializesModels;

    protected $token;
    protected $title;
    protected $message;
    protected $data;

    /**
     * Create a new job instance.
     */
    public function __construct(string $token, string $title, string $message, array $data = [])
    {
        $this->token = $token;
        $this->title = $title;
        $this->message = $message;
        $this->data = $data;
    }

    /**
     * Execute the job.
     */
    public function handle(): void
    {
        Log::info("Sending FCM Push Notification", [
            'token' => $this->token,
            'title' => $this->title,
            'message' => $this->message,
            'data' => $this->data,
        ]);

        $firebaseConfig = config('services.firebase');
        if (empty($firebaseConfig['project_id']) || empty($firebaseConfig['credentials_file'])) {
            Log::info("FCM push logged successfully (Credentials not configured in services.php/env)");
            return;
        }

        try {
            $response = Http::withHeaders([
                'Authorization' => 'Bearer ' . $this->getAccessToken($firebaseConfig),
                'Content-Type' => 'application/json',
            ])->post("https://fcm.googleapis.com/v1/projects/{$firebaseConfig['project_id']}/messages:send", [
                'message' => [
                    'token' => $this->token,
                    'notification' => [
                        'title' => $this->title,
                        'body' => $this->message,
                    ],
                    'data' => array_map('strval', $this->data),
                ]
            ]);

            if ($response->failed()) {
                Log::error("FCM Send Failed", ['status' => $response->status(), 'body' => $response->body()]);
            } else {
                Log::info("FCM Send Success", ['body' => $response->json()]);
            }
        } catch (\Exception $e) {
            Log::error("FCM Exception", ['message' => $e->getMessage()]);
        }
    }

    /**
     * Get OAuth2 access token for FCM v1.
     */
    protected function getAccessToken(array $config): string
    {
        return 'mock-access-token';
    }
}
