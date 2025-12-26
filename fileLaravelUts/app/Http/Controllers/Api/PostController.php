<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Post;
use App\Models\Like;
use App\Models\Notification;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;

class PostController extends Controller
{
    public function index(Request $request)
    {
        $posts = Post::with(['user', 'comments.user', 'likes'])
            ->where('privacy', 'public')
            ->orWhere(function ($query) use ($request) {
                $query->where('privacy', 'friends')
                      ->where('user_id', $request->user()->id);
            })
            ->orWhere('user_id', $request->user()->id)
            ->latest()
            ->paginate(10);

        return response()->json([
            'success' => true,
            'data' => $posts,
        ]);
    }

    public function store(Request $request)
    {
        $request->validate([
            'content' => 'required|string',
            'image' => 'nullable|image|mimes:jpeg,png,jpg,gif|max:2048',
            'video' => 'nullable|mimes:mp4,mov,avi|max:10240',
            'privacy' => 'nullable|in:public,friends,private',
            'location' => 'nullable|string',
        ]);

        $data = $request->only(['content', 'privacy', 'location']);
        $data['user_id'] = $request->user()->id;
        $data['privacy'] = $request->privacy ?? 'public';

        // Handle image upload
        if ($request->hasFile('image')) {
            $imagePath = $request->file('image')->store('posts', 'public');
            $data['image'] = $imagePath;
        }

        // Handle video upload
        if ($request->hasFile('video')) {
            $videoPath = $request->file('video')->store('posts/videos', 'public');
            $data['video'] = $videoPath;
        }

        $post = Post::create($data);
        $post->load('user');

        return response()->json([
            'success' => true,
            'message' => 'Post created successfully',
            'data' => $post,
        ], 201);
    }

    public function show($id)
    {
        $post = Post::with(['user', 'comments.user', 'likes'])->findOrFail($id);

        return response()->json([
            'success' => true,
            'data' => $post,
        ]);
    }

    public function update(Request $request, $id)
    {
        $post = Post::findOrFail($id);

        // Check if user owns the post
        if ($post->user_id !== $request->user()->id) {
            return response()->json([
                'success' => false,
                'message' => 'Unauthorized',
            ], 403);
        }

        $request->validate([
            'content' => 'required|string',
            'privacy' => 'nullable|in:public,friends,private',
            'location' => 'nullable|string',
        ]);

        $post->update($request->only(['content', 'privacy', 'location']));

        return response()->json([
            'success' => true,
            'message' => 'Post updated successfully',
            'data' => $post,
        ]);
    }

    public function destroy(Request $request, $id)
    {
        $post = Post::findOrFail($id);

        // Check if user owns the post
        if ($post->user_id !== $request->user()->id) {
            return response()->json([
                'success' => false,
                'message' => 'Unauthorized',
            ], 403);
        }

        // Delete images if exists
        if ($post->image) {
            Storage::disk('public')->delete($post->image);
        }
        if ($post->video) {
            Storage::disk('public')->delete($post->video);
        }

        $post->delete();

        return response()->json([
            'success' => true,
            'message' => 'Post deleted successfully',
        ]);
    }

    public function like(Request $request, $id)
    {
        $post = Post::findOrFail($id);
        $userId = $request->user()->id;

        $like = Like::where('user_id', $userId)
                    ->where('likeable_type', Post::class)
                    ->where('likeable_id', $id)
                    ->first();

        if ($like) {
            // Unlike
            $like->delete();
            $post->decrement('likes_count');
            
            return response()->json([
                'success' => true,
                'message' => 'Post unliked',
                'liked' => false,
            ]);
        } else {
            // Like
            Like::create([
                'user_id' => $userId,
                'likeable_type' => Post::class,
                'likeable_id' => $id,
            ]);
            $post->increment('likes_count');

            // Create notification
            if ($post->user_id !== $userId) {
                Notification::create([
                    'user_id' => $post->user_id,
                    'from_user_id' => $userId,
                    'type' => 'like',
                    'notifiable_type' => Post::class,
                    'notifiable_id' => $id,
                    'message' => $request->user()->name . ' liked your post',
                ]);
            }

            return response()->json([
                'success' => true,
                'message' => 'Post liked',
                'liked' => true,
            ]);
        }
    }

    public function userPosts($userId)
    {
        $posts = Post::with(['user', 'comments', 'likes'])
            ->where('user_id', $userId)
            ->latest()
            ->paginate(10);

        return response()->json([
            'success' => true,
            'data' => $posts,
        ]);
    }
}
