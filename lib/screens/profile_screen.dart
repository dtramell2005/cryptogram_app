import 'package:cryptogram_app/screens/edit_profile_screen.dart';
import 'package:cryptogram_app/screens/hint_coin_store_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'dart:io';
import 'package:provider/provider.dart';
import 'package:cryptogram_app/core/provider/user_provider.dart';
import 'package:cryptogram_app/core/data/user.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Future<void> _navigateToEditProfile(User user) async {
    final updatedUser = await Navigator.push<User>(
      context,
      MaterialPageRoute(
        builder: (context) => EditProfileScreen(user: user),
      ),
    );

    if (updatedUser != null && mounted) {
      // The provider/session is already updated in EditProfileScreen,
      // so just call setState to refresh the UI if needed.
      setState(() {});
    }
  }

  void _logoutUser() {
    Provider.of<UserProvider>(context, listen: false).logout();
    Navigator.pushNamedAndRemoveUntil(
      context,
      '/welcome',
      (Route<dynamic> route) => false,
    );
  }

  void _loginUser() {
    Navigator.pushReplacementNamed(context, '/home');
  }

  void _navigateToHintStore() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const HintCoinStoreScreen(),
      ),
    );
  }

  Widget _buildAvatar(User user) {
    final avatar = user.avatar;
    if (avatar.startsWith('Initial:')) {
      // Initial avatar: show colored circle with initial
      final initial = user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U';
      return CircleAvatar(
        radius: 50,
        backgroundColor: user.avatarColor,
        child: Text(
          initial,
          style: TextStyle(
            color: Colors.white,
            fontSize: 32,
            fontWeight: FontWeight.bold,
            shadows: [
              Shadow(
                offset: Offset(1.0, 1.0),
                blurRadius: 2.0,
                // ignore: deprecated_member_use
                color: Colors.black.withOpacity(0.5),
              ),
            ],
          ),
        ),
      );
    } else if (avatar.endsWith('.svg')) {
      // SVG avatar: show colored circle with SVG inside
      return CircleAvatar(
        radius: 50,
        backgroundColor: user.avatarColor,
        child: ClipOval(
          child: SvgPicture.asset(
            avatar,
            fit: BoxFit.cover,
            width: 100,
            height: 100,
          ),
        ),
      );
    } else {
      // Image avatar: show colored circle with image inside
      return CircleAvatar(
        radius: 50,
        backgroundColor: user.avatarColor,
        child: ClipOval(
          child: Image.file(
            File(avatar),
            fit: BoxFit.cover,
            width: 100,
            height: 100,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final user = userProvider.currentUser;
    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('No user found. Please log in.')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildAvatar(user),
              const SizedBox(height: 20),
              Text('Username: ${user.name}', style: const TextStyle(fontSize: 20)),
              
              const SizedBox(height: 16),
              
              // Enhanced Hint Coins Display
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.green.shade100, Colors.green.shade200],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      // ignore: deprecated_member_use
                      color: Colors.green.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Row(
                        children: [
                          Icon(Icons.monetization_on, color: Colors.green.shade700, size: 20),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'Hint Coins: ${user.hintCoins}',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.green.shade800,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      flex: 2,
                      child: ElevatedButton.icon(
                        onPressed: _navigateToHintStore,
                        icon: const Icon(Icons.add_shopping_cart, size: 14),
                        label: const Text('Store', style: TextStyle(fontSize: 12)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green.shade600,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          minimumSize: const Size(0, 32),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 30),
              SizedBox(
                width: 200,
                child: ElevatedButton(
                  onPressed: () => _navigateToEditProfile(user),
                  child: const Text('Edit Profile'),
                ),
              ),
              const SizedBox(height: 15),
              SizedBox(
                width: 200,
                child: ElevatedButton(
                  onPressed: _loginUser,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                  ),
                  child: const Text('Login'),
                ),
              ),
              const SizedBox(height: 15),
              SizedBox(
                width: 200,
                child: ElevatedButton(
                  onPressed: _logoutUser,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade700,
                  ),
                  child: const Text('Log Out'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}