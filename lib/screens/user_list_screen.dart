// ignore_for_file: use_build_context_synchronously
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'dart:math';
import 'package:cryptogram_app/core/data/user.dart';
import 'package:cryptogram_app/core/provider/user_provider.dart';

// If the above import does not resolve the error, define a minimal User class below or check the path.
// Uncomment below if you do not have a User class defined:

// class User {
//   final String name;
//   User({required this.name});
//   static User empty() => User(name: '');
// }
// import 'package:cryptogram_app/routes.dart'; // Uncomment if you use AppRoutes

class UserListScreen extends StatefulWidget {
  final String username;
  final String gender;
  final User user;

  const UserListScreen({
    super.key,
    required this.username,
    required this.gender,
    required this.user,
  });

  // If using onGenerateRoute, this named constructor helps
  UserListScreen.fromArgs(Map<String, dynamic> args)
      : username = args['username'] ?? '',
        gender = args['gender'] ?? '',
        user = (args['user'] as User?) ?? User.empty(),
        super(key: args['key']);

  @override
  UserListScreenState createState() => UserListScreenState();
}

class UserListScreenState extends State<UserListScreen> {
  String? selectedAvatar;
  Color? defaultAvatarColor;
  final ImagePicker _picker = ImagePicker();

  UserListScreenState() : defaultAvatarColor = _generateRandomColor();

  Widget _buildAvatarOption(String assetPath) {
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedAvatar = assetPath;
        });
      },
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: selectedAvatar == assetPath ? Colors.green : Colors.grey[300]!,
            width: 3,
          ),
        ),
        padding: const EdgeInsets.all(4),
        child: CircleAvatar(
          radius: 32,
          backgroundColor: Colors.transparent,
          child: SvgPicture.asset(
            assetPath,
            width: 56,
            height: 56,
          ),
        ),
      ),
    );
  }

  static Color _generateRandomColor() {
    Random random = Random();
    return Color.fromARGB(
      255,
      random.nextInt(256),
      random.nextInt(256),
      random.nextInt(256),
    );
  }

  @override
  void initState() {
    super.initState();
    selectedAvatar = 'default';
  }

  @override
  Widget build(BuildContext context) {
    String userInitial = widget.username.isNotEmpty ? widget.username[0].toUpperCase() : "";

    List<String> avatarOptions = widget.gender.trim().toLowerCase() == 'male'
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

    return Scaffold(
      appBar: AppBar(title: const Text('User Profile')),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: () {
                  setState(() {
                    selectedAvatar = 'default';
                  });
                },
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: selectedAvatar == 'default' ? Colors.green : Colors.grey[300]!,
                      width: 3,
                    ),
                  ),
                  child: CircleAvatar(
                    radius: 40,
                    backgroundColor: defaultAvatarColor,
                    child: Text(
                      userInitial,
                      style: const TextStyle(color: Colors.white, fontSize: 24),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                widget.username,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              const Text('Select an avatar or upload from device'),
              const SizedBox(height: 10),
              SizedBox(
                height: 100,
                child: Wrap(
                  spacing: 10,
                  alignment: WrapAlignment.center,
                  children: avatarOptions.map((assetPath) => _buildAvatarOption(assetPath)).toList(),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () async {
                  final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
                  if (image != null) {
                    setState(() {
                      selectedAvatar = image.path;
                    });
                  }
                },
                child: const Text('Upload Avatar'),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () async {
                  String avatarToPass = selectedAvatar == 'default'
                      ? 'Initial:${widget.username.isNotEmpty ? widget.username[0].toUpperCase() : 'U'}'
                      : selectedAvatar!;

                  // Update the user's avatar in the UserProvider
                  try {
                    final userProvider = Provider.of<UserProvider>(context, listen: false);
                    final currentUser = userProvider.currentUser;
                    
                    if (currentUser != null) {
                      // Create updated user with new avatar
                      final updatedUser = currentUser.copyWith(
                        avatar: avatarToPass,
                        avatarColor: selectedAvatar == 'default' ? defaultAvatarColor : currentUser.avatarColor,
                      );
                      
                      // Update the user in the provider (this will also update Firebase)
                      await userProvider.updateUser(updatedUser);
                    }
                  } catch (e) {
                    // Handle error silently or show user-friendly message
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Failed to update profile. Please try again.')),
                      );
                    }
                    return; // Exit if update failed
                  }

                  // Show a confirmation
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Profile Updated Successfully')),
                  );

                  // Navigate to the profile screen
                  Navigator.pushNamed(
                    context,
                    // AppRoutes.profile, // Use this if you have AppRoutes imported
                    '/profile',
                  );
                },
                child: const Text('Enter'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}