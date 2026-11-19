// auth_wrapper.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cryptogram_app/screens/welcome_screen.dart';
import 'package:cryptogram_app/screens/home_screen.dart';
import 'package:cryptogram_app/core/provider/user_provider.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<UserProvider>(
      builder: (context, userProvider, child) {
        // Show loading while checking session
        if (userProvider.isCheckingSession) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // If user is logged in, show home screen
        if (userProvider.isLoggedIn) {
          return const HomeScreen();
        }

        // Otherwise show welcome/login screen
        return const WelcomeScreen();
      },
    );
  }
}