class ApiConfig {
  // Ganti dengan IP address komputer Anda jika testing di device fisik
  // Untuk Android Emulator gunakan: 10.0.2.2
  // Untuk iOS Simulator gunakan: localhost
  // Untuk Physical Device gunakan: IP lokal komputer (cek dengan ipconfig)
  static const String baseUrl = 'http://192.168.0.10:8000/api';
  
  // Endpoints
  static const String register = '$baseUrl/register';
  static const String login = '$baseUrl/login';
  static const String logout = '$baseUrl/logout';
  static const String me = '$baseUrl/me';
  static const String posts = '$baseUrl/posts';
  static const String stories = '$baseUrl/stories';
  static const String notifications = '$baseUrl/notifications';
  static const String conversations = '$baseUrl/conversations';
  
  // Helper methods
  static String postById(int id) => '$baseUrl/posts/$id';
  static String postLike(int id) => '$baseUrl/posts/$id/like';
  static String postComments(int postId) => '$baseUrl/posts/$postId/comments';
  static String userPosts(int userId) => '$baseUrl/users/$userId/posts';
  static String profile(int id) => '$baseUrl/profile/$id';
  static String followUser(int userId) => '$baseUrl/profile/$userId/follow';
  static String sendMessage(int userId) => '$baseUrl/messages/$userId';
}
