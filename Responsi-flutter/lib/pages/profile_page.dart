import 'package:flutter/material.dart';
import 'package:responsi/pages/following_page.dart';
import 'edit_profile_page.dart';
import 'settings_page.dart';
import 'sign_in_screen.dart';
import '../services/token_storage.dart';
import '../services/api_service.dart';

class ProfilePage extends StatefulWidget {
  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _isGridView = true;
  bool _isLoggedIn = false;
  bool _isLoading = true;
  
  Map<String, dynamic>? _userData;
  List<dynamic> _userPosts = [];
  int? _userId;

  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    final isLoggedIn = await TokenStorage.isLoggedIn();
    if (isLoggedIn) {
      final userId = await TokenStorage.getUserId();
      setState(() {
        _isLoggedIn = isLoggedIn;
        _userId = userId;
      });
      await _loadProfileData();
    } else {
      setState(() {
        _isLoggedIn = false;
        _isLoading = false;
      });
    }
  }

  Future<void> _loadProfileData() async {
    if (_userId == null) {
      setState(() {
        _isLoading = false;
      });
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Load profile and posts in parallel
      final results = await Future.wait([
        ApiService.getProfile(_userId!),
        ApiService.getUserPosts(_userId!),
      ]);

      final profileResult = results[0];
      final postsResult = results[1];

      setState(() {
        if (profileResult['success']) {
          _userData = profileResult['data'];
        }
        if (postsResult['success']) {
          // Check if data is List or needs to be accessed differently
          var posts = postsResult['data'];
          if (posts is List) {
            _userPosts = posts;
          } else if (posts is Map && posts['data'] != null) {
            _userPosts = posts['data'] is List ? posts['data'] : [];
          } else {
            _userPosts = [];
          }
        }
        _isLoading = false;
      });

      if (!profileResult['success'] || !postsResult['success']) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading profile data'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Center(child: CircularProgressIndicator());
    }

    if (!_isLoggedIn) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.person_off_outlined, size: 80, color: Colors.grey[400]),
              SizedBox(height: 24),
              Text('Login Required', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              SizedBox(height: 12),
              Text('You need to login first to view and create your profile', textAlign: TextAlign.center),
              SizedBox(height: 32),
              ElevatedButton(
                onPressed: () {
                  Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => SignInScreen()));
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFFFF6B35),
                  padding: EdgeInsets.symmetric(horizontal: 48, vertical: 16),
                ),
                child: Text('Login Now', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadProfileData,
      child: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            floating: true,
            pinned: true,
            automaticallyImplyLeading: false,
            title: Text('Profile', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 24)),
            actions: [
              IconButton(
                icon: Icon(Icons.settings_outlined, color: Colors.orange, size: 28),
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => SettingsPage()));
                },
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('@${_userData?['username'] ?? 'username'}', style: TextStyle(color: Colors.grey[600], fontSize: 14)),
                            SizedBox(height: 4),
                            Text(_userData?['name'] ?? 'Loading...', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22)),
                            SizedBox(height: 4),
                            Text(_userData?['profession'] ?? 'No profession', style: TextStyle(color: Colors.orange, fontSize: 16)),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () async {
                          final result = await Navigator.push(context, MaterialPageRoute(builder: (context) => EditProfilePage(userData: _userData)));
                          if (result == true) _loadProfileData();
                        },
                        child: Container(
                          width: 90,
                          height: 90,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.orange, width: 3),
                            color: Colors.grey[300],
                          ),
                          child: Icon(Icons.person, size: 40),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20),
                  if (_userData?['bio'] != null) Text(_userData!['bio'], style: TextStyle(fontSize: 14)),
                  SizedBox(height: 20),
                  Container(
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [Color(0xFFFF6B35), Color(0xFFF7931E)]),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatItem('${_userData?['posts_count'] ?? 0}', 'Posts'),
                        Container(width: 1, height: 40, color: Colors.white30),
                        _buildStatItem('${_userData?['followers_count'] ?? 0}', 'Followers'),
                        Container(width: 1, height: 40, color: Colors.white30),
                        _buildStatItem('${_userData?['following_count'] ?? 0}', 'Following'),
                      ],
                    ),
                  ),
                  SizedBox(height: 20),
                  Text('My Posts', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                ],
              ),
            ),
          ),
          _userPosts.isEmpty
              ? SliverToBoxAdapter(child: Center(child: Padding(padding: EdgeInsets.all(40), child: Text('No posts yet'))))
              : SliverPadding(
                  padding: EdgeInsets.all(20),
                  sliver: SliverGrid(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final post = _userPosts[index];
                        return Container(
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Center(child: Text(post['content'] ?? 'Post', maxLines: 3)),
                        );
                      },
                      childCount: _userPosts.length,
                    ),
                  ),
                ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String value, String label) {
    return Column(
      children: [
        Text(value, style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
        Text(label, style: TextStyle(color: Colors.white, fontSize: 14)),
      ],
    );
  }
}
