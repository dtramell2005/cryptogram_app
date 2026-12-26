import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:email_validator/email_validator.dart';
import 'package:cryptogram_app/screens/user_list_screen.dart';
import 'package:cryptogram_app/core/provider/user_provider.dart';
import 'package:cryptogram_app/utils/responsive_utils.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  RegisterScreenState createState() => RegisterScreenState();
}

class RegisterScreenState extends State<RegisterScreen> {
  // Form fields
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  String? _selectedGender;
  bool _isLoading = false;
  bool _obscurePassword = true;

  // Form key for validation
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Initialize ResponsiveUtils
    ResponsiveUtils.init(context);
    
    return Scaffold(
      appBar: AppBar(title: const Text('Registration')),
      body: Padding(
        padding: ResponsiveUtils.paddingAll16,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                TextFormField(
                  controller: _usernameController,
                  decoration: const InputDecoration(labelText: 'Username'),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a username';
                    }
                    if (value.length < 4) {
                      return 'Username must be at least 4 characters';
                    }
                    return null;
                  },
                ),
                SizedBox(height: ResponsiveUtils.scale(16)),
                TextFormField(
                  controller: _emailController,
                  decoration: const InputDecoration(labelText: 'Email'),
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter an email';
                    }
                    if (!EmailValidator.validate(value)) {
                      return 'Please enter a valid email';
                    }
                    return null;
                  },
                ),
                SizedBox(height: ResponsiveUtils.scale(16)),
                TextFormField(
                  controller: _passwordController,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    suffixIcon: IconButton(
                      tooltip: _obscurePassword
                          ? 'Show password'
                          : 'Hide password',
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility
                            : Icons.visibility_off,
                      ),
                      onPressed: () {
                        setState(() => _obscurePassword = !_obscurePassword);
                      },
                    ),
                  ),
                  obscureText: _obscurePassword,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a password';
                    }
                    if (value.length < 6) {
                      return 'Password must be at least 6 characters';
                    }
                    return null;
                  },
                ),
                SizedBox(height: ResponsiveUtils.scale(16)),
                DropdownButtonFormField<String>(
                  hint: const Text('Select Gender'),
                  value: _selectedGender,
                  onChanged: (String? newValue) {
                    setState(() {
                      _selectedGender = newValue;
                    });
                  },
                  items: <String>['Male', 'Female', 'Other']
                      .map<DropdownMenuItem<String>>((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please select a gender';
                    }
                    return null;
                  },
                ),
                SizedBox(height: ResponsiveUtils.scale(24)),
                ElevatedButton(
                  onPressed: _isLoading ? null : _handleRegistration,
                  child: _isLoading
                      ? const CircularProgressIndicator()
                      : const Text('Register'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleRegistration() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final username = _usernameController.text.trim();
      final email = _emailController.text.trim();
      final password = _passwordController.text;

      // Use Firebase authentication through UserProvider
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      await userProvider.register(
        email: email,
        password: password,
        name: username,
        skinTone: 1, // Default value
        gender: _selectedGender?.toLowerCase() ?? 'other',
        avatar: 'default', // Default avatar
      );

      if (!mounted) return;

      // Navigate to UserListScreen with the Firebase user
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => UserListScreen(
            username: username,
            gender: _selectedGender ?? 'Other',
            user: userProvider.currentUser!, // Pass the Firebase user
          ),
        ),
      );
      
    } catch (e) {
      if (!mounted) return;
      String errorMessage = e.toString();
      
      // Clean up error message formatting
      if (errorMessage.contains('AuthException:')) {
        errorMessage = errorMessage.replaceFirst('AuthException: ', '');
      }
      if (errorMessage.contains('Registration failed:')) {
        errorMessage = errorMessage.replaceFirst('Registration failed: ', '');
      }
      
      // Provide specific guidance for email already in use
      if (errorMessage.contains('email-already-in-use') || 
          errorMessage.contains('already in use') ||
          errorMessage.contains('email address is already in use')) {
        
        // Show dialog for existing user
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: const Text('Account Already Exists'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('An account with this email already exists.'),
                  const SizedBox(height: 10),
                  Text('Welcome back, ${_emailController.text.trim()}!'),
                  const SizedBox(height: 10),
                  const Text('Would you like to log in instead?'),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context); // Close dialog
                    Navigator.pushReplacementNamed(context, '/login');
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                  child: const Text('Go to Login'),
                ),
              ],
            );
          },
        );
      } else {
        // Show generic error message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Registration failed: $errorMessage')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
}
