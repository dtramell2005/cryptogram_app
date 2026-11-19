import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_svg/svg.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:provider/provider.dart';
import 'package:cryptogram_app/core/data/user.dart';
// import '../providers/user_provider.dart'; // Adjust path as needed
import 'package:cryptogram_app/core/provider/user_provider.dart';

class EditProfileScreen extends StatefulWidget {
  final User user;

  const EditProfileScreen({
    super.key,
    required this.user,
  });

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  String? _selectedAvatar;
  late Color _selectedColor;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    // If user has an Initial: avatar, set to 'default' for the editing UI
    _selectedAvatar = widget.user.avatar.startsWith('Initial:') ? 'default' : widget.user.avatar;
    _selectedColor = widget.user.avatarColor;

    // SVG precaching is not available in flutter_svg 2.2.1+.
    // If/when a public API is provided, add SVG precaching logic here for smoother avatar rendering.
  }

  List<String> _getAvatarOptions() {
    return widget.user.gender.toLowerCase() == 'male'
        ? [
            'assets/avatars/male/avatar_shade_1.svg',
            'assets/avatars/male/avatar_shade_3.svg',
            'assets/avatars/male/avatar_shade_5.svg',
            'assets/avatars/male/avatar_shade_6.svg',
          ]
        : [
            'assets/avatars/female/avatar_shade_7.svg',
            'assets/avatars/female/avatar_shade_9.svg',
            'assets/avatars/female/avatar_shade_11.svg',
            'assets/avatars/female/avatar_shade_12.svg',
          ];
  }

  Future<void> _pickImage() async {
    try {
      final image = await _picker.pickImage(source: ImageSource.gallery);
      if (image != null && mounted) {
        setState(() => _selectedAvatar = image.path);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to pick image')),
        );
      }
    }
  }

  Future<void> _saveChanges() async {
    // Determine the avatar value to save
    String avatarToSave;
    if (_selectedAvatar == 'default') {
      // Use the Initial: format for initials
      avatarToSave = 'Initial:${widget.user.name[0].toUpperCase()}';
    } else {
      avatarToSave = _selectedAvatar!;
    }

    // Build updated user object
    final updatedUser = widget.user.copyWith(
      avatar: avatarToSave,
      avatarColor: _selectedColor,
    );

    // 1. Update in provider/session (persists session)
    if (mounted) {
      await Provider.of<UserProvider>(context, listen: false).updateProfile(updatedUser);
    }

    // 2. Pop and return to previous screen
    if (mounted) {
      Navigator.pop(context, updatedUser);
    }
  }

  Widget _buildAvatarOption(String path) {
    return GestureDetector(
      onTap: () => setState(() => _selectedAvatar = path),
      child: Container(
        width: 70,
        height: 70,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: _selectedAvatar == path ? Colors.green : Colors.grey,
            width: 2,
          ),
        ),
        child: SvgPicture.asset(path),
      ),
    );
  }

  Widget _buildCurrentAvatar() {
    final Color greenColor = Colors.green.shade700;
    if (_selectedAvatar == null || _selectedAvatar == 'default' || _selectedAvatar!.startsWith('Initial:')) {
      return CircleAvatar(
        radius: 40,
        backgroundColor: greenColor,
        child: Text(
          widget.user.name[0].toUpperCase(),
          style: const TextStyle(fontSize: 24, color: Colors.white),
        ),
      );
    } else if (_selectedAvatar!.endsWith('.svg')) {
      return CircleAvatar(
        radius: 40,
        backgroundColor: greenColor,
        child: ClipOval(
          child: SvgPicture.asset(_selectedAvatar!, width: 80, height: 80, fit: BoxFit.cover),
        ),
      );
    } else {
      return CircleAvatar(
        radius: 40,
        backgroundColor: greenColor,
        child: ClipOval(
          child: Image.file(
            File(_selectedAvatar!),
            width: 80,
            height: 80,
            fit: BoxFit.cover,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: _saveChanges,
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _buildCurrentAvatar(),
              const SizedBox(height: 20),
              Text(
                widget.user.name,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 30),
              const Text(
                'Select Avatar',
                style: TextStyle(fontSize: 18),
              ),
              const SizedBox(height: 15),
              ElevatedButton(
                onPressed: () => setState(() => _selectedAvatar = 'default'),
                child: const Text('Use Initial'),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: MediaQuery.of(context).size.width * 0.8,
                child: Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 15,
                  runSpacing: 15,
                  children: _getAvatarOptions().map(_buildAvatarOption).toList(),
                ),
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: _pickImage,
                child: const Text('Upload Photo'),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: 200,
                child: ElevatedButton(
                  onPressed: _saveChanges,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                  child: const Text('Save Changes'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}