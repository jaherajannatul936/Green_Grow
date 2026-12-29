import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:green_grow/screens/signup.dart';
import 'package:green_grow/screens/admin_login.dart';
import 'package:green_grow/screens/role_based_home.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _isPasswordVisible = false;

  final supabase = Supabase.instance.client;

  // Authenticate with Supabase first. Profile synchronization is a separate
  // database task and must never be reported as an invalid password.
  Future<void> _handleLogin() async {
    final email = _emailController.text.trim().toLowerCase();
    // Do not trim passwords: whitespace can be a legitimate password character.
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      _showSnackBar("Please enter both email and password");
      return;
    }
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
      _showSnackBar("Please enter a valid email address.");
      return;
    }

    setState(() => _isLoading = true);
    try {
      final response = await supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
      final user = response.user;
      if (user == null || response.session == null) {
        _showSnackBar(
          "Supabase did not create a login session. Verify your email address and try again.",
        );
        return;
      }

      // Repairs missing public.users / public.profiles rows securely on the
      // server. This RPC is supplied in SUPABASE_AUTH_FIX.sql. A database
      // setup issue is reported separately from authentication success.
      String? setupWarning;
      try {
        await supabase
            .rpc('ensure_my_profile')
            .timeout(const Duration(seconds: 10));
      } on PostgrestException catch (e) {
        debugPrint(
          'Account profile repair failed: ${e.message} '
          '(code: ${e.code}, details: ${e.details})',
        );
        setupWarning =
            'You are signed in, but account data setup is incomplete. '
            'Run SUPABASE_AUTH_FIX.sql in your Supabase SQL Editor.';
      } on TimeoutException catch (e) {
        debugPrint('Account profile repair timed out: $e');
        setupWarning =
            'You are signed in, but account setup timed out. Check your connection and database setup.';
      } catch (e, stack) {
        debugPrint('Account profile repair error: $e\n$stack');
        setupWarning =
            'You are signed in, but account data could not be synchronized. '
            'Check SUPABASE_AUTH_FIX.sql in your Supabase project.';
      }
      try {
        await supabase
            .from('users')
            .update({'last_active': DateTime.now().toUtc().toIso8601String()})
            .eq('id', user.id);
      } catch (e) {
        debugPrint('Could not update user last_active: $e');
        setupWarning ??=
            'Your login succeeded, but your activity time could not be saved.';
      }

      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const RoleBasedHome()),
      );
      if (setupWarning != null) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(setupWarning, style: GoogleFonts.poppins()),
            backgroundColor: Colors.orange.shade800,
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.all(10),
          ),
        );
      }
    } on AuthException catch (e) {
      final message = e.message.toLowerCase();
      if (message.contains('email not confirmed') ||
          message.contains('email_not_confirmed')) {
        _showSnackBar(
          "Your email is not verified yet. Open the confirmation email from Supabase, then log in again.",
        );
      } else if (message.contains('invalid login credentials')) {
        _showSnackBar(
          "Invalid email or password. Check the email used during registration and try again.",
        );
      } else if (message.contains('too many requests')) {
        _showSnackBar("Too many attempts. Please wait and try again.");
      } else {
        debugPrint('Supabase authentication error: ${e.message}');
        _showSnackBar(e.message);
      }
    } catch (e, stack) {
      debugPrint('Login error: $e\n$stack');
      _showSnackBar(
        "Could not connect to the login service. Check your internet connection and Supabase project settings.",
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handlePasswordReset() async {
    final email = _emailController.text.trim().toLowerCase();
    if (email.isEmpty ||
        !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
      _showSnackBar("Enter your valid email first to reset your password.");
      return;
    }
    try {
      await supabase.auth.resetPasswordForEmail(email);
      if (mounted) {
        _showSnackBar(
          "Password reset email sent. Check your inbox.",
          isError: false,
        );
      }
    } on AuthException catch (e) {
      if (mounted) {
        _showSnackBar(e.message);
      }
    } catch (e) {
      debugPrint('Password reset error: $e');
      if (mounted) {
        _showSnackBar("Could not send reset email. Please try again.");
      }
    }
  }

  // Common snackbar for alerts
  void _showSnackBar(String message, {bool isError = true}) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.poppins()),
        backgroundColor: isError ? Colors.redAccent : Colors.green,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryGreen = Color(0xFF00A844);
    const Color darkGreen = Color(0xFF004D40);
    const Color backgroundColor = Color(0xFFF1FDF5);
    const Color inputFieldGrey = Color(0xFFF3F4F6);

    return Scaffold(
      backgroundColor: backgroundColor,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo Section
              Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  color: primaryGreen,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.eco_outlined,
                  color: Colors.white,
                  size: 45,
                ),
              ),
              const SizedBox(height: 15),
              Text(
                "GreenGrow",
                style: GoogleFonts.poppins(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: darkGreen,
                ),
              ),
              Text(
                "Academic Plantation Tracking",
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: Colors.blueGrey,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 35),

              // Login Card UI
              Container(
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Welcome Back",
                      style: GoogleFonts.poppins(
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF002B49),
                      ),
                    ),
                    const SizedBox(height: 25),
                    _buildLabel("Email"),
                    _buildTextField(
                      "Enter your email",
                      inputFieldGrey,
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 20),
                    _buildLabel("Password"),
                    _buildTextField(
                      "Enter your password",
                      inputFieldGrey,
                      isPassword: true,
                      controller: _passwordController,
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: _isLoading ? null : _handlePasswordReset,
                        child: Text(
                          "Forgot password?",
                          style: GoogleFonts.poppins(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Login Action Button
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryGreen,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        onPressed: _isLoading ? null : _handleLogin,
                        child: _isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(
                                "Login",
                                style: GoogleFonts.poppins(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 25),

                    // Navigation Links (Register & Admin)
                    Center(
                      child: Column(
                        children: [
                          GestureDetector(
                            onTap: () {
                              ScaffoldMessenger.of(context).clearSnackBars();
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const SignupScreen(),
                                ),
                              );
                            },
                            child: RichText(
                              text: TextSpan(
                                style: GoogleFonts.poppins(
                                  color: Colors.black54,
                                  fontSize: 14,
                                ),
                                children: [
                                  const TextSpan(
                                    text: "Don't have an account? ",
                                  ),
                                  TextSpan(
                                    text: "Register",
                                    style: GoogleFonts.poppins(
                                      color: primaryGreen,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 15),

                          // Admin Portal Link
                          InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const AdminLoginScreen(),
                                ),
                              );
                            },
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.shield_outlined,
                                  size: 18,
                                  color: Colors.blueGrey,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  "Admin Login",
                                  style: GoogleFonts.poppins(
                                    color: Colors.blueGrey,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Custom Label Widget
  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        text,
        style: GoogleFonts.poppins(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: Colors.blueGrey[800],
        ),
      ),
    );
  }

  // Custom TextField Widget
  Widget _buildTextField(
    String hint,
    Color bgColor, {
    bool isPassword = false,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      obscureText: isPassword && !_isPasswordVisible,
      keyboardType: keyboardType,
      style: GoogleFonts.poppins(fontSize: 15),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.poppins(color: Colors.grey[500], fontSize: 14),
        filled: true,
        fillColor: bgColor,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        suffixIcon: isPassword
            ? IconButton(
                tooltip: _isPasswordVisible ? 'Hide password' : 'Show password',
                icon: Icon(
                  _isPasswordVisible ? Icons.visibility_off : Icons.visibility,
                ),
                onPressed: () {
                  setState(() => _isPasswordVisible = !_isPasswordVisible);
                },
              )
            : null,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
