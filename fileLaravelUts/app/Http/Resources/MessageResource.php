<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class MessageResource extends JsonResource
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
            'conversation_id' => $this->conversation_id,
            'sender' => new UserResource($this->whenLoaded('sender')),
            'content' => $this->content,
            'image' => $this->image ? asset('storage/' . $this->image) : null,
            'is_read' => $this->is_read,
            'created_at' => $this->created_at->toISOString(),
        ];
    }
}
