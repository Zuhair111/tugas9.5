import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/api_service.dart';

class EditProfilePage extends StatefulWidget {
  final Map<String, dynamic>? userData;

  EditProfilePage({this.userData});

  @override
  _EditProfilePageState createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  late TextEditingController _nameController;
  late TextEditingController _usernameController;
  late TextEditingController _professionController;
  late TextEditingController _bioController;
  late TextEditingController _locationController;
  late TextEditingController _phoneController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.userData?['name'] ?? '',
    );
    _usernameController = TextEditingController(
      text: widget.userData?['username'] ?? '',
    );
    _professionController = TextEditingController(
      text: widget.userData?['profession'] ?? '',
    );
    _bioController = TextEditingController(text: widget.userData?['bio'] ?? '');
    _locationController = TextEditingController(
      text: widget.userData?['location'] ?? '',
    );
    _phoneController = TextEditingController(
      text: widget.userData?['phone'] ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _professionController.dispose();
    _bioController.dispose();
    _locationController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (_isSaving) return;

    setState(() {
      _isSaving = true;
    });

    final result = await ApiService.updateProfile(
      name: _nameController.text.isEmpty ? null : _nameController.text,
      username: _usernameController.text.isEmpty
          ? null
          : _usernameController.text,
      profession: _professionController.text.isEmpty
          ? null
          : _professionController.text,
      bio: _bioController.text.isEmpty ? null : _bioController.text,
      location: _locationController.text.isEmpty
          ? null
          : _locationController.text,
      phone: _phoneController.text.isEmpty ? null : _phoneController.text,
    );

    setState(() {
      _isSaving = false;
    });

    if (result['success']) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Profile updated successfully!'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context, true); // Return true to indicate success
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Failed to update profile'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.close, color: Colors.black, size: 28),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Edit profile',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        actions: [
          IconButton(
            icon: _isSaving
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
                    ),
                  )
                : Icon(Icons.check, color: Colors.black, size: 28),
            onPressed: _isSaving ? null : _saveProfile,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Profile Photo
            SizedBox(height: 20),
            Stack(
              alignment: Alignment.center,
              children: [
                CircleAvatar(
                  radius: 60,
                  backgroundImage: NetworkImage(
                    'https://randomuser.me/api/portraits/women/68.jpg',
                  ),
                ),
              ],
            ),
            SizedBox(height: 15),
            GestureDetector(
              onTap: _changeProfilePhoto,
              child: Text(
                'Change profile photo',
                style: TextStyle(
                  color: Color(0xFF6C5CE7),
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),

            SizedBox(height: 30),

            // Name Field
            _buildTextField(
              label: 'Name',
              controller: _nameController,
              icon: Icons.person_outline,
            ),

            SizedBox(height: 20),

            // Username Field
            _buildTextField(
              label: 'Username',
              controller: _usernameController,
              icon: Icons.alternate_email,
            ),

            SizedBox(height: 20),

            // Profession Field
            _buildTextField(
              label: 'Profession',
              controller: _professionController,
              icon: Icons.work_outline,
            ),

            SizedBox(height: 20),

            // Location Field
            _buildTextField(
              label: 'Location',
              controller: _locationController,
              icon: Icons.location_on_outlined,
            ),

            SizedBox(height: 20),

            // Phone Field
            _buildTextField(
              label: 'Phone',
              controller: _phoneController,
              icon: Icons.phone_outlined,
            ),

            SizedBox(height: 20),

            // Bio Field
            _buildTextField(
              label: 'Bio',
              controller: _bioController,
              maxLines: 4,
              icon: Icons.description_outlined,
            ),

            SizedBox(height: 30),

            // Action Links
            _buildActionLink('Switch to professional account', () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Switch to professional account')),
              );
            }),

            SizedBox(height: 20),

            _buildActionLink('Create avatar', () {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text('Create avatar')));
            }),

            SizedBox(height: 20),

            _buildActionLink('Personal information settings', () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Personal information settings')),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    int maxLines = 1,
    IconData? icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.grey[700],
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLines: maxLines,
          decoration: InputDecoration(
            prefixIcon: icon != null
                ? Icon(icon, color: Colors.grey[600])
                : null,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Color(0xFFFF6B35), width: 2),
            ),
            contentPadding: EdgeInsets.symmetric(
              horizontal: icon != null ? 12 : 15,
              vertical: 12,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionLink(String text, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          text,
          style: TextStyle(
            color: Color(0xFF6C5CE7),
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Future<void> _changeProfilePhoto() async {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Change Profile Photo',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20),
            ListTile(
              leading: Icon(Icons.camera_alt, color: Color(0xFF6C5CE7)),
              title: Text('Take Photo'),
              onTap: () async {
                Navigator.pop(context);
                try {
                  final ImagePicker picker = ImagePicker();
                  final XFile? image = await picker.pickImage(
                    source: ImageSource.camera,
                  );
                  if (image != null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Photo captured: ${image.name}'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error capturing photo')),
                  );
                }
              },
            ),
            ListTile(
              leading: Icon(Icons.photo_library, color: Color(0xFF6C5CE7)),
              title: Text('Choose from Gallery'),
              onTap: () async {
                Navigator.pop(context);
                try {
                  final ImagePicker picker = ImagePicker();
                  final XFile? image = await picker.pickImage(
                    source: ImageSource.gallery,
                  );
                  if (image != null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Photo selected: ${image.name}'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error selecting photo')),
                  );
                }
              },
            ),
            ListTile(
              leading: Icon(Icons.delete, color: Colors.red),
              title: Text('Remove Photo', style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text('Photo removed')));
              },
            ),
          ],
        ),
      ),
    );
  }
}
