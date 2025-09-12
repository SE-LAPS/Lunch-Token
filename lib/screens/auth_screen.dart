import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/admin_service.dart';
import '../utils/constants.dart';
import 'admin/admin_dashboard_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({Key? key}) : super(key: key);

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  
  bool _isLogin = true;
  bool _isLoading = false;
  String _selectedRole = 'User'; // Default to User role

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 60),
                Icon(
                  Icons.restaurant,
                  size: 80,
                  color: AppColors.primary,
                ),
                const SizedBox(height: 24),
                Text(
                  'Lunch Token',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 48),
                
                if (!_isLogin) ...[
                  TextFormField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      labelText: 'Full Name',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your name';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                ],
                
                // Role Selection Dropdown
                DropdownButtonFormField<String>(
                  value: _selectedRole,
                  decoration: InputDecoration(
                    labelText: 'Login as',
                    prefixIcon: Icon(
                      _selectedRole == 'Admin' ? Icons.admin_panel_settings : Icons.person,
                      color: _selectedRole == 'Admin' ? AppColors.warning : AppColors.primary,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  items: [
                    DropdownMenuItem<String>(
                      value: 'User',
                      child: Row(
                        children: [
                          Icon(Icons.person, color: AppColors.primary, size: 20),
                          const SizedBox(width: 8),
                          const Text('User'),
                        ],
                      ),
                    ),
                    DropdownMenuItem<String>(
                      value: 'Admin',
                      child: Row(
                        children: [
                          Icon(Icons.admin_panel_settings, color: AppColors.warning, size: 20),
                          const SizedBox(width: 8),
                          const Text('Administrator'),
                        ],
                      ),
                    ),
                  ],
                  onChanged: (String? newValue) {
                    setState(() {
                      _selectedRole = newValue!;
                      // Force login mode for admin
                      if (_selectedRole == 'Admin') {
                        _isLogin = true;
                      }
                      // Clear form when switching roles
                      _emailController.clear();
                      _passwordController.clear();
                      _nameController.clear();
                    });
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please select a role';
                    }
                    return null;
                  },
                ),
                
                const SizedBox(height: 16),
                
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: _selectedRole == 'Admin' ? 'Admin Email' : 'Email',
                    hintText: _selectedRole == 'Admin' ? 'admin@gmail.com' : 'Enter your email',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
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
                const SizedBox(height: 16),
                
                TextFormField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: _selectedRole == 'Admin' ? 'Admin Password' : 'Password',
                    hintText: _selectedRole == 'Admin' ? 'admin123' : 'Enter your password',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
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
                const SizedBox(height: 24),
                
                ElevatedButton(
                  onPressed: _isLoading ? null : _handleAuth,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _selectedRole == 'Admin' 
                        ? AppColors.warning 
                        : AppColors.primary,
                  ),
                  child: _isLoading 
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                          _selectedRole == 'Admin' 
                              ? 'Login as Admin'
                              : (_isLogin ? 'Sign In' : 'Sign Up'),
                        ),
                ),
                
                const SizedBox(height: 16),
                
                if (_selectedRole != 'Admin') ...[
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _isLogin = !_isLogin;
                      });
                    },
                    child: Text(
                      _isLogin 
                          ? 'Don\'t have an account? Sign Up'
                          : 'Already have an account? Sign In',
                    ),
                  ),
                ] else ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppColors.warning.withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: AppColors.warning,
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Admin accounts can only login, not register',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.warning,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleAuth() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    String? error;

    if (_selectedRole == 'Admin') {
      // Handle admin authentication
      if (!_isLogin) {
        error = 'Admin registration is not allowed';
      } else {
        final adminService = Provider.of<AdminService>(context, listen: false);
        print('Attempting admin login...');
        final success = await adminService.loginAdmin(
          _emailController.text.trim(),
          _passwordController.text.trim(),
        );
        
        print('Admin login result: $success');
        
        if (success) {
          print('Admin login successful, checking if mounted before navigation...');
          // Check if widget is still mounted before navigation
          if (mounted) {
            print('Widget mounted, navigating to auth (AuthWrapper will redirect to admin)...');
            Navigator.of(context).pushNamedAndRemoveUntil(
              '/auth', 
              (route) => false,
            );
            print('Navigation command sent');
          } else {
            print('Widget unmounted, admin login completed - AuthWrapper will handle redirect');
          }
          return;
        } else {
          error = 'Invalid admin credentials';
          print('Admin login failed: $error');
        }
      }
    } else {
      // Handle user authentication
      final authService = Provider.of<AuthService>(context, listen: false);
      
      if (_isLogin) {
        error = await authService.signIn(
          _emailController.text.trim(),
          _passwordController.text.trim(),
        );
      } else {
        error = await authService.signUp(
          _emailController.text.trim(),
          _passwordController.text.trim(),
          _nameController.text.trim(),
        );
      }
    }

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    super.dispose();
  }
}