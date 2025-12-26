<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class StoryResource extends JsonResource
{
    /**
     * Transform the resource into an array.
     *
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'user' => new UserResource($this->whenLoaded('user')),
            'media_url' => asset('storage/' . $this->media_url),
            'media_type' => $this->media_type,
            'views_count' => $this->views_count,
            'expires_at' => $this->expires_at->toISOString(),
            'is_expired' => $this->isExpired(),
            'created_at' => $this->created_at->toISOString(),
        ];
    }
}
