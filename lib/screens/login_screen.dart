import 'package:cryptogram_app/core/provider/user_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cryptogram_app/routes.dart';
import 'package:cryptogram_app/services/navigation_service.dart';

// Make sure the path above is correct and that user_provider.dart defines a class named UserProvider.

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _isResettingPassword = false;
  bool _obscurePassword = true;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final email = _emailController.text.trim();
      final password = _passwordController.text;

      // Use Firebase authentication through UserProvider
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      await userProvider.login(email, password);

      // Show welcome back message
      if (mounted && userProvider.currentUser != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Welcome back, ${userProvider.currentUser!.name}!'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );
      }

      // Navigate to home using NavigationService
      NavigationService.replaceWith(AppRoutes.home);

    } catch (e) {
      setState(() {
        String errorMessage = e.toString().replaceFirst('Exception: ', '');
        if (errorMessage.contains('AuthException:')) {
          errorMessage = errorMessage.replaceFirst('AuthException: ', '');
        }
        
        // Provide user-friendly error messages
        if (errorMessage.contains('user-not-found') || 
            errorMessage.contains('invalid-email') ||
            errorMessage.contains('Invalid credentials')) {
          _errorMessage = 'No account found with this email. Please check your email or create a new account.';
        } else if (errorMessage.contains('wrong-password') || 
                   errorMessage.contains('invalid-credential')) {
          _errorMessage = 'Incorrect password. Please try again or reset your password.';
        } else if (errorMessage.contains('too-many-requests')) {
          _errorMessage = 'Too many failed attempts. Please wait a moment before trying again.';
        } else if (errorMessage.contains('network-request-failed')) {
          _errorMessage = 'Network error. Please check your internet connection.';
        } else {
          _errorMessage = errorMessage;
        }
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _navigateToRegister() {
    NavigationService.navigateTo(AppRoutes.register);
  }

  Future<void> _handlePasswordReset() async {
    final email = _emailController.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid email address first.')),
      );
      return;
    }

    setState(() => _isResettingPassword = true);
    try {
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      await userProvider.resetPassword(email);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'If an account exists for that email, password reset instructions have been sent.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      final errorMessage = e.toString();
      late final String message;
      if (errorMessage.contains('user-not-found')) {
        message =
            'If an account exists for that email, password reset instructions have been sent.';
      } else if (errorMessage.contains('invalid-email')) {
        message = 'Please enter a valid email address.';
      } else if (errorMessage.contains('too-many-requests')) {
        message = 'Too many requests. Please wait before trying again.';
      } else if (errorMessage.contains('network-request-failed')) {
        message = 'Network error. Check your connection and try again.';
      } else {
        message = 'Could not send the password reset email. Please try again.';
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } finally {
      if (mounted) setState(() => _isResettingPassword = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Login'),
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 30),
                // Header with logo/icon
                const Icon(Icons.lock_open, size: 80, color: Colors.green),
                const SizedBox(height: 20),
                const Text(
                  'Welcome Back',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                const Text(
                  'Sign in to continue your crypto journey',
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),
                
                // Email Field
                TextFormField(
                  controller: _emailController,
                  decoration: InputDecoration(
                    labelText: 'Email',
                    prefixIcon: const Icon(Icons.email),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your email';
                    }
                    if (!value.contains('@')) {
                      return 'Please enter a valid email';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                
                // Password Field
                TextFormField(
                  controller: _passwordController,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(Icons.lock),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword 
                          ? Icons.visibility 
                          : Icons.visibility_off
                      ),
                      onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                    ),
                  ),
                  obscureText: _obscurePassword,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your password';
                    }
                    if (value.length < 6) {
                      return 'Password must be at least 6 characters';
                    }
                    return null;
                  },
                ),
                
                // Forgot password link
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed:
                        _isResettingPassword ? null : _handlePasswordReset,
                    child: Text(
                      _isResettingPassword ? 'Sending...' : 'Forgot Password?',
                      style: const TextStyle(color: Colors.green),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                
                // Error message
                if (_errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                  ),
                
                // Login Button
                SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _handleLogin,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green[800],
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            'LOGIN',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white),
                          ),
                  ),
                ),
                const SizedBox(height: 30),
                
                // Divider with "OR"
                const Row(children: [
                  Expanded(child: Divider()),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10),
                    child: Text('OR', style: TextStyle(color: Colors.grey)),
                  ),
                  Expanded(child: Divider()),
                ]),
                const SizedBox(height: 30),
                
                // Register prompt
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("Don't have an account?"),
                    TextButton(
                      onPressed: _navigateToRegister,
                      child: const Text(
                        'Register here',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.green),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}