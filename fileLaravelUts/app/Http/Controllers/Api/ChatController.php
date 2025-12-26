<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Conversation;
use App\Models\Message;
use App\Models\Notification;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;

class ChatController extends Controller
{
    public function conversations(Request $request)
    {
        $userId = $request->user()->id;

        $conversations = Conversation::where('user1_id', $userId)
            ->orWhere('user2_id', $userId)
            ->with(['user1', 'user2', 'lastMessage'])
            ->orderBy('last_message_at', 'desc')
            ->get()
            ->map(function ($conversation) use ($userId) {
                return [
                    'id' => $conversation->id,
                    'other_user' => $conversation->getOtherUser($userId),
                    'last_message' => $conversation->lastMessage,
                    'last_message_at' => $conversation->last_message_at,
                ];
            });

        return response()->json([
            'success' => true,
            'data' => $conversations,
        ]);
    }

    public function messages(Request $request, $conversationId)
    {
        $userId = $request->user()->id;

        $conversation = Conversation::where('id', $conversationId)
            ->where(function ($query) use ($userId) {
                $query->where('user1_id', $userId)
                      ->orWhere('user2_id', $userId);
            })
            ->firstOrFail();

        $messages = Message::with('sender')
            ->where('conversation_id', $conversationId)
            ->orderBy('created_at', 'asc')
            ->paginate(50);

        // Mark messages as read
        Message::where('conversation_id', $conversationId)
            ->where('sender_id', '!=', $userId)
            ->where('is_read', false)
            ->update(['is_read' => true]);

        return response()->json([
            'success' => true,
            'data' => $messages,
        ]);
    }

    public function sendMessage(Request $request, $userId)
    {
        $request->validate([
            'content' => 'required_without:image|string',
            'image' => 'nullable|image|mimes:jpeg,png,jpg,gif|max:2048',
        ]);

        $currentUserId = $request->user()->id;

        // Find or create conversation
        $conversation = Conversation::where(function ($query) use ($currentUserId, $userId) {
            $query->where('user1_id', $currentUserId)
                  ->where('user2_id', $userId);
        })->orWhere(function ($query) use ($currentUserId, $userId) {
            $query->where('user1_id', $userId)
                  ->where('user2_id', $currentUserId);
        })->first();

        if (!$conversation) {
            $conversation = Conversation::create([
                'user1_id' => $currentUserId,
                'user2_id' => $userId,
                'last_message_at' => now(),
            ]);
        }

        $data = [
            'conversation_id' => $conversation->id,
            'sender_id' => $currentUserId,
            'content' => $request->content,
        ];

        // Handle image upload
        if ($request->hasFile('image')) {
            $imagePath = $request->file('image')->store('messages', 'public');
            $data['image'] = $imagePath;
        }

        $message = Message::create($data);
        $message->load('sender');

        // Update conversation last message time
        $conversation->update(['last_message_at' => now()]);

        // Create notification
        Notification::create([
            'user_id' => $userId,
            'from_user_id' => $currentUserId,
            'type' => 'message',
            'notifiable_type' => Message::class,
            'notifiable_id' => $message->id,
            'message' => $request->user()->name . ' sent you a message',
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Message sent successfully',
            'data' => $message,
        ], 201);
    }

    public function deleteMessage(Request $request, $conversationId, $messageId)
    {
        $message = Message::where('conversation_id', $conversationId)
            ->where('id', $messageId)
            ->firstOrFail();

        // Check if user owns the message
        if ($message->sender_id !== $request->user()->id) {
            return response()->json([
                'success' => false,
                'message' => 'Unauthorized',
            ], 403);
        }

        // Delete image if exists
        if ($message->image) {
            Storage::disk('public')->delete($message->image);
        }

        $message->delete();

        return response()->json([
            'success' => true,
            'message' => 'Message deleted successfully',
        ]);
    }
}
