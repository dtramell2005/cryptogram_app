import 'package:flutter/material.dart';
import 'package:cryptogram_app/utils/responsive_utils.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Initialize ResponsiveUtils
    ResponsiveUtils.init(context);
    
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.green.shade100, Colors.green.shade50],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: ResponsiveUtils.paddingAll24,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // App Logo/Icon
                Icon(
                  Icons.psychology,
                  size: ResponsiveUtils.scale(100),
                  color: Colors.green,
                ),
                SizedBox(height: ResponsiveUtils.scale(30)),
                
                // Welcome Title
                Text(
                  'Welcome to Cryptogram',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: ResponsiveUtils.scale(32),
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
                SizedBox(height: ResponsiveUtils.scale(10)),
                
                // Subtitle
                Text(
                  'The FBA Edition',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: ResponsiveUtils.scale(18),
                    fontWeight: FontWeight.w600,
                    color: Colors.green,
                  ),
                ),
                SizedBox(height: ResponsiveUtils.scale(20)),
                
                // Description
                Text(
                  'Solve encrypted puzzles, earn rewards, and challenge your mind with cryptogram puzzles!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: ResponsiveUtils.scale(16),
                    color: Colors.grey,
                  ),
                ),
                SizedBox(height: ResponsiveUtils.scale(50)),
                
                // Login Button (for existing users)
                SizedBox(
                  width: double.infinity,
                  height: ResponsiveUtils.scale(55),
                  child: ElevatedButton(
                    onPressed: () => Navigator.pushNamed(context, '/login'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(ResponsiveUtils.scale(12)),
                      ),
                    ),
                    child: Text(
                      'LOGIN',
                      style: TextStyle(
                        fontSize: ResponsiveUtils.scale(18),
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: ResponsiveUtils.scale(20)),
                
                // Register Button (for new users)
                SizedBox(
                  width: double.infinity,
                  height: ResponsiveUtils.scale(55),
                  child: OutlinedButton(
                    onPressed: () => Navigator.pushNamed(context, '/register'),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Colors.green, width: ResponsiveUtils.scale(2)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(ResponsiveUtils.scale(12)),
                      ),
                    ),
                    child: Text(
                      'CREATE ACCOUNT',
                      style: TextStyle(
                        fontSize: ResponsiveUtils.scale(18),
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: ResponsiveUtils.scale(30)),
                
                // Helper text
                Text(
                  'New to Cryptogram? Create an account to get started.\nAlready have an account? Welcome back!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: ResponsiveUtils.scale(14),
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}