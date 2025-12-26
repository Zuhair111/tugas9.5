<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Story;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;

class StoryController extends Controller
{
    public function index(Request $request)
    {
        $stories = Story::with('user')
            ->active()
            ->orderBy('created_at', 'desc')
            ->get()
            ->groupBy('user_id');

        return response()->json([
            'success' => true,
            'data' => $stories,
        ]);
    }

    public function store(Request $request)
    {
        $request->validate([
            'media' => 'required|file|mimes:jpeg,png,jpg,gif,mp4,mov|max:10240',
            'media_type' => 'required|in:image,video',
        ]);

        $mediaPath = $request->file('media')->store('stories', 'public');

        $story = Story::create([
            'user_id' => $request->user()->id,
            'media_url' => $mediaPath,
            'media_type' => $request->media_type,
            'expires_at' => now()->addHours(24), // Stories expire after 24 hours
        ]);

        $story->load('user');

        return response()->json([
            'success' => true,
            'message' => 'Story created successfully',
            'data' => $story,
        ], 201);
    }

    public function show($id)
    {
        $story = Story::with('user')->findOrFail($id);

        // Increment views count
        $story->increment('views_count');

        return response()->json([
            'success' => true,
            'data' => $story,
        ]);
    }

    public function destroy(Request $request, $id)
    {
        $story = Story::findOrFail($id);

        // Check if user owns the story
        if ($story->user_id !== $request->user()->id) {
            return response()->json([
                'success' => false,
                'message' => 'Unauthorized',
            ], 403);
        }

        // Delete media file
        if ($story->media_url) {
            Storage::disk('public')->delete($story->media_url);
        }

        $story->delete();

        return response()->json([
            'success' => true,
            'message' => 'Story deleted successfully',
        ]);
    }

    public function userStories($userId)
    {
        $stories = Story::with('user')
            ->where('user_id', $userId)
            ->active()
            ->orderBy('created_at', 'desc')
            ->get();

        return response()->json([
            'success' => true,
            'data' => $stories,
        ]);
    }
}
