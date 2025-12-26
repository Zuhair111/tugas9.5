<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Comment;
use App\Models\Post;
use App\Models\Like;
use App\Models\Notification;
use Illuminate\Http\Request;

class CommentController extends Controller
{
    public function index($postId)
    {
        $comments = Comment::with(['user', 'likes'])
            ->where('post_id', $postId)
            ->latest()
            ->paginate(20);

        return response()->json([
            'success' => true,
            'data' => $comments,
        ]);
    }

    public function store(Request $request, $postId)
    {
        $request->validate([
            'content' => 'required|string',
        ]);

        $post = Post::findOrFail($postId);

        $comment = Comment::create([
            'user_id' => $request->user()->id,
            'post_id' => $postId,
            'content' => $request->content,
        ]);

        $post->increment('comments_count');
        $comment->load('user');

        // Create notification
        if ($post->user_id !== $request->user()->id) {
            Notification::create([
                'user_id' => $post->user_id,
                'from_user_id' => $request->user()->id,
                'type' => 'comment',
                'notifiable_type' => Post::class,
                'notifiable_id' => $postId,
                'message' => $request->user()->name . ' commented on your post',
            ]);
        }

        return response()->json([
            'success' => true,
            'message' => 'Comment created successfully',
            'data' => $comment,
        ], 201);
    }

    public function update(Request $request, $postId, $commentId)
    {
        $request->validate([
            'content' => 'required|string',
        ]);

        $comment = Comment::where('post_id', $postId)
            ->where('id', $commentId)
            ->firstOrFail();

        // Check if user owns the comment
        if ($comment->user_id !== $request->user()->id) {
            return response()->json([
                'success' => false,
                'message' => 'Unauthorized',
            ], 403);
        }

        $comment->update(['content' => $request->content]);

        return response()->json([
            'success' => true,
            'message' => 'Comment updated successfully',
            'data' => $comment,
        ]);
    }

    public function destroy(Request $request, $postId, $commentId)
    {
        $comment = Comment::where('post_id', $postId)
            ->where('id', $commentId)
            ->firstOrFail();

        // Check if user owns the comment
        if ($comment->user_id !== $request->user()->id) {
            return response()->json([
                'success' => false,
                'message' => 'Unauthorized',
            ], 403);
        }

        $comment->delete();
        Post::find($postId)->decrement('comments_count');

        return response()->json([
            'success' => true,
            'message' => 'Comment deleted successfully',
        ]);
    }

    public function like(Request $request, $postId, $commentId)
    {
        $comment = Comment::where('post_id', $postId)
            ->where('id', $commentId)
            ->firstOrFail();

        $userId = $request->user()->id;

        $like = Like::where('user_id', $userId)
                    ->where('likeable_type', Comment::class)
                    ->where('likeable_id', $commentId)
                    ->first();

        if ($like) {
            // Unlike
            $like->delete();
            $comment->decrement('likes_count');
            
            return response()->json([
                'success' => true,
                'message' => 'Comment unliked',
                'liked' => false,
            ]);
        } else {
            // Like
            Like::create([
                'user_id' => $userId,
                'likeable_type' => Comment::class,
                'likeable_id' => $commentId,
            ]);
            $comment->increment('likes_count');

            return response()->json([
                'success' => true,
                'message' => 'Comment liked',
                'liked' => true,
            ]);
        }
    }
}
