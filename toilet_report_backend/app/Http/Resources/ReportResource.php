<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;
use Illuminate\Support\Facades\Storage;

class ReportResource extends JsonResource
{
    /**
     * Transform the resource into an array.
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'report_code' => $this->report_code,
            'title' => $this->title,
            'description' => $this->description,
            'status' => $this->status,
            'priority' => $this->priority,
            'handler_notes' => $this->handler_notes,
            'rejection_reason' => $this->rejection_reason,
            'user' => new UserResource($this->whenLoaded('user')),
            'toilet' => new ToiletResource($this->whenLoaded('toilet')),
            'category' => new CategoryResource($this->whenLoaded('category')),
            'handler' => new UserResource($this->whenLoaded('handler')),
            'photos' => $this->when($this->relationLoaded('photos'), function () {
                return $this->photos->map(function ($photo) {
                    return [
                        'id' => $photo->id,
                        'photo_url' => url('api/v1/images/' . $photo->photo_path),
                        'photo_type' => $photo->photo_type,
                        'uploaded_by' => $photo->uploaded_by,
                        'created_at' => $photo->created_at?->toDateTimeString(),
                    ];
                });
            }),
            'handled_at' => $this->handled_at?->toDateTimeString(),
            'completed_at' => $this->completed_at?->toDateTimeString(),
            'created_at' => $this->created_at?->toDateTimeString(),
            'updated_at' => $this->updated_at?->toDateTimeString(),
        ];
    }
}
