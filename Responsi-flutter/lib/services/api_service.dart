import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import 'token_storage.dart';

class ApiService {
  // Get headers with token
  static Future<Map<String, String>> _getHeaders({bool includeToken = true}) async {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (includeToken) {
      final token = await TokenStorage.getToken();
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    return headers;
  }

  // Register
  static Future<Map<String, dynamic>> register({
    required String name,
    required String username,
    required String email,
    required String password,
  }) async {
    try {
      print('Registering user: $email');
      print('API URL: ${ApiConfig.register}');
      
      final response = await http.post(
        Uri.parse(ApiConfig.register),
        headers: await _getHeaders(includeToken: false),
        body: jsonEncode({
          'name': name,
          'username': username,
          'email': email,
          'password': password,
        }),
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');
      
      final data = jsonDecode(response.body);

      if (response.statusCode == 201 && data['success'] == true) {
        // Save token and user data
        await TokenStorage.saveToken(data['data']['token']);
        await TokenStorage.saveUserData(
          userId: data['data']['user']['id'],
          name: data['data']['user']['name'],
          email: data['data']['user']['email'],
        );
        return {'success': true, 'data': data['data']};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Registration failed'
        };
      }
    } catch (e) {
      print('Register error: $e');
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  // Login
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.login),
        headers: await _getHeaders(includeToken: false),
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        // Save token and user data
        await TokenStorage.saveToken(data['data']['token']);
        await TokenStorage.saveUserData(
          userId: data['data']['user']['id'],
          name: data['data']['user']['name'],
          email: data['data']['user']['email'],
        );
        return {'success': true, 'data': data['data']};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Login failed'
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  // Logout
  static Future<Map<String, dynamic>> logout() async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.logout),
        headers: await _getHeaders(),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        await TokenStorage.clearAll();
        return {'success': true, 'message': 'Logged out successfully'};
      } else {
        return {'success': false, 'message': data['message'] ?? 'Logout failed'};
      }
    } catch (e) {
      // Clear token anyway on error
      await TokenStorage.clearAll();
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  // Get Posts (Feed)
  static Future<Map<String, dynamic>> getPosts({int page = 1}) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.posts}?page=$page'),
        headers: await _getHeaders(),
      );

      if (response.statusCode == 401) {
        await TokenStorage.clearAll();
        return {'success': false, 'message': 'Unauthorized. Please login again.'};
      }

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'data': data['data']};
      } else {
        return {'success': false, 'message': data['message'] ?? 'Failed to load posts'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  // Create Post
  static Future<Map<String, dynamic>> createPost({
    required String content,
    String? privacy,
    String? location,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.posts),
        headers: await _getHeaders(),
        body: jsonEncode({
          'content': content,
          'privacy': privacy ?? 'public',
          'location': location,
        }),
      );

      if (response.statusCode == 401) {
        await TokenStorage.clearAll();
        return {'success': false, 'message': 'Unauthorized. Please login again.'};
      }

      final data = jsonDecode(response.body);

      if (response.statusCode == 201) {
        return {'success': true, 'data': data['data']};
      } else {
        return {'success': false, 'message': data['message'] ?? 'Failed to create post'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  // Like/Unlike Post
  static Future<Map<String, dynamic>> toggleLikePost(int postId) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.postLike(postId)),
        headers: await _getHeaders(),
      );

      if (response.statusCode == 401) {
        await TokenStorage.clearAll();
        return {'success': false, 'message': 'Unauthorized. Please login again.'};
      }

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'data': data};
      } else {
        return {'success': false, 'message': data['message'] ?? 'Failed to toggle like'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  // Get Comments
  static Future<Map<String, dynamic>> getComments(int postId) async {
    try {
      final response = await http.get(
        Uri.parse(ApiConfig.postComments(postId)),
        headers: await _getHeaders(),
      );

      if (response.statusCode == 401) {
        await TokenStorage.clearAll();
        return {'success': false, 'message': 'Unauthorized. Please login again.'};
      }

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'data': data['data']};
      } else {
        return {'success': false, 'message': data['message'] ?? 'Failed to load comments'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  // Add Comment
  static Future<Map<String, dynamic>> addComment({
    required int postId,
    required String content,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.postComments(postId)),
        headers: await _getHeaders(),
        body: jsonEncode({'content': content}),
      );

      if (response.statusCode == 401) {
        await TokenStorage.clearAll();
        return {'success': false, 'message': 'Unauthorized. Please login again.'};
      }

      final data = jsonDecode(response.body);

      if (response.statusCode == 201) {
        return {'success': true, 'data': data['data']};
      } else {
        return {'success': false, 'message': data['message'] ?? 'Failed to add comment'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  // Get User Profile
  static Future<Map<String, dynamic>> getUserProfile(int userId) async {
    try {
      final response = await http.get(
        Uri.parse(ApiConfig.profile(userId)),
        headers: await _getHeaders(),
      );

      if (response.statusCode == 401) {
        await TokenStorage.clearAll();
        return {'success': false, 'message': 'Unauthorized. Please login again.'};
      }

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'data': data['data']};
      } else {
        return {'success': false, 'message': data['message'] ?? 'Failed to load profile'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  // Delete Post
  static Future<Map<String, dynamic>> deletePost(int postId) async {
    try {
      final response = await http.delete(
        Uri.parse(ApiConfig.postById(postId)),
        headers: await _getHeaders(),
      );

      if (response.statusCode == 401) {
        await TokenStorage.clearAll();
        return {'success': false, 'message': 'Unauthorized. Please login again.'};
      }

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'message': 'Post deleted successfully'};
      } else {
        return {'success': false, 'message': data['message'] ?? 'Failed to delete post'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  // Get Profile
  static Future<Map<String, dynamic>> getProfile(int userId) async {
    try {
      final response = await http.get(
        Uri.parse(ApiConfig.profile(userId)),
        headers: await _getHeaders(),
      );

      if (response.statusCode == 401) {
        await TokenStorage.clearAll();
        return {'success': false, 'message': 'Unauthorized. Please login again.'};
      }

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'data': data['data']};
      } else {
        return {'success': false, 'message': data['message'] ?? 'Failed to load profile'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  // Update Profile
  static Future<Map<String, dynamic>> updateProfile({
    String? name,
    String? username,
    String? email,
    String? bio,
    String? profession,
    String? phone,
    String? birthDate,
    String? location,
  }) async {
    try {
      final body = <String, dynamic>{};
      if (name != null) body['name'] = name;
      if (username != null) body['username'] = username;
      if (email != null) body['email'] = email;
      if (bio != null) body['bio'] = bio;
      if (profession != null) body['profession'] = profession;
      if (phone != null) body['phone'] = phone;
      if (birthDate != null) body['birth_date'] = birthDate;
      if (location != null) body['location'] = location;

      final response = await http.put(
        Uri.parse('${ApiConfig.baseUrl}/profile'),
        headers: await _getHeaders(),
        body: jsonEncode(body),
      );

      if (response.statusCode == 401) {
        await TokenStorage.clearAll();
        return {'success': false, 'message': 'Unauthorized. Please login again.'};
      }

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        // Update stored user data
        if (data['data']['name'] != null) {
          final prefs = await TokenStorage.saveUserData(
            userId: data['data']['id'],
            name: data['data']['name'],
            email: data['data']['email'],
          );
        }
        return {'success': true, 'data': data['data'], 'message': data['message']};
      } else {
        return {'success': false, 'message': data['message'] ?? 'Failed to update profile'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  // Get User Posts
  static Future<Map<String, dynamic>> getUserPosts(int userId) async {
    try {
      final response = await http.get(
        Uri.parse(ApiConfig.userPosts(userId)),
        headers: await _getHeaders(),
      );

      if (response.statusCode == 401) {
        await TokenStorage.clearAll();
        return {'success': false, 'message': 'Unauthorized. Please login again.'};
      }

      final data = jsonDecode(response.body);
      print('getUserPosts response: $data');

      if (response.statusCode == 200) {
        // Check if data is paginated or direct array
        var posts = data['data'];
        if (posts is Map && posts['data'] != null) {
          // Paginated response
          return {'success': true, 'data': posts['data']};
        } else {
          // Direct array response
          return {'success': true, 'data': posts};
        }
      } else {
        return {'success': false, 'message': data['message'] ?? 'Failed to load user posts'};
      }
    } catch (e) {
      print('getUserPosts error: $e');
      return {'success': false, 'message': 'Network error: $e'};
    }
  }
}
