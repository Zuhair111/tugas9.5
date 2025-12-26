<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\User;
use App\Models\Follow;
use App\Models\Notification;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;

class ProfileController extends Controller
{
    public function show($id)
    {
        $user = User::with(['posts', 'followers', 'following'])
            ->withCount(['posts', 'followers', 'following'])
            ->findOrFail($id);

        return response()->json([
            'success' => true,
            'data' => $user,
        ]);
    }

    public function update(Request $request)
    {
        $user = $request->user();

        $request->validate([
            'name' => 'nullable|string|max:255',
            'username' => 'nullable|string|max:255|unique:users,username,' . $user->id,
            'email' => 'nullable|string|email|max:255|unique:users,email,' . $user->id,
            'bio' => 'nullable|string',
            'profession' => 'nullable|string',
            'phone' => 'nullable|string',
            'birth_date' => 'nullable|date',
            'location' => 'nullable|string',
            'profile_image' => 'nullable|image|mimes:jpeg,png,jpg|max:2048',
            'cover_image' => 'nullable|image|mimes:jpeg,png,jpg|max:2048',
        ]);

        $data = $request->except(['profile_image', 'cover_image']);

        // Handle profile image upload
        if ($request->hasFile('profile_image')) {
            // Delete old image
            if ($user->profile_image) {
                Storage::disk('public')->delete($user->profile_image);
            }
            $data['profile_image'] = $request->file('profile_image')->store('profiles', 'public');
        }

        // Handle cover image upload
        if ($request->hasFile('cover_image')) {
            // Delete old image
            if ($user->cover_image) {
                Storage::disk('public')->delete($user->cover_image);
            }
            $data['cover_image'] = $request->file('cover_image')->store('covers', 'public');
        }

        $user->update($data);

        return response()->json([
            'success' => true,
            'message' => 'Profile updated successfully',
            'data' => $user,
        ]);
    }

    public function follow(Request $request, $userId)
    {
        $currentUserId = $request->user()->id;

        if ($currentUserId == $userId) {
            return response()->json([
                'success' => false,
                'message' => 'You cannot follow yourself',
            ], 400);
        }

        $follow = Follow::where('follower_id', $currentUserId)
                        ->where('following_id', $userId)
                        ->first();

        if ($follow) {
            // Unfollow
            $follow->delete();
            
            return response()->json([
                'success' => true,
                'message' => 'Unfollowed successfully',
                'following' => false,
            ]);
        } else {
            // Follow
            Follow::create([
                'follower_id' => $currentUserId,
                'following_id' => $userId,
            ]);

            // Create notification
            Notification::create([
                'user_id' => $userId,
                'from_user_id' => $currentUserId,
                'type' => 'follow',
                'notifiable_type' => User::class,
                'notifiable_id' => $userId,
                'message' => $request->user()->name . ' started following you',
            ]);

            return response()->json([
                'success' => true,
                'message' => 'Followed successfully',
                'following' => true,
            ]);
        }
    }

    public function followers($userId)
    {
        $user = User::findOrFail($userId);
        $followers = $user->followers()->paginate(20);

        return response()->json([
            'success' => true,
            'data' => $followers,
        ]);
    }

    public function following($userId)
    {
        $user = User::findOrFail($userId);
        $following = $user->following()->paginate(20);

        return response()->json([
            'success' => true,
            'data' => $following,
        ]);
    }

    public function search(Request $request)
    {
        $query = $request->input('q');

        $users = User::where('name', 'LIKE', "%{$query}%")
                     ->orWhere('username', 'LIKE', "%{$query}%")
                     ->limit(20)
                     ->get();

        return response()->json([
            'success' => true,
            'data' => $users,
        ]);
    }
}
