import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'login_screen.dart';

const Color _primary = Color(0xFF2B4C59);

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;
  bool _isTermsAccepted = false;
  
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _signUp() async {
    final fullName = _fullNameController.text.trim();
    final email = _emailController.text.trim();
    final mobile = _mobileController.text.trim();
    final password = _passwordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    if (fullName.isEmpty || email.isEmpty || mobile.isEmpty || password.isEmpty || confirmPassword.isEmpty) {
      _showSnackbar('Please fill in all fields');
      return;
    }

    if (!_isTermsAccepted) {
      _showSnackbar('Please agree to the Terms and Conditions');
      return;
    }

    if (password != confirmPassword) {
      _showSnackbar('Passwords do not match');
      return;
    }

    if (password.length < 6) {
      _showSnackbar('Password must be at least 6 characters');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      await FirebaseFirestore.instance.collection('users').doc(userCredential.user!.uid).set({
        'username': fullName,
        'email': email,
        'mobile': mobile,
        'favorites': [],
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Account created successfully! Please login.', style: GoogleFonts.poppins(fontSize: 13)),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
      }
    } on FirebaseAuthException catch (e) {
      String message = 'Sign up failed';
      if (e.code == 'email-already-in-use') {
        message = 'Email already in use';
      } else if (e.code == 'invalid-email') {
        message = 'Invalid email address';
      } else if (e.code == 'weak-password') {
        message = 'Password is too weak';
      }
      _showSnackbar(message);
    } catch (e) {
      _showSnackbar('An error occurred. Please try again.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.poppins(fontSize: 13)),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _showTermsDialog() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        title: Text('Terms and Conditions', style: GoogleFonts.poppins(fontWeight: FontWeight.w700, color: isDark ? Colors.white : Colors.black)),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTermsText(isDark),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close', style: GoogleFonts.poppins(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _isTermsAccepted = true;
              });
              Navigator.pop(context);
              _showSnackbar('You have agreed to the Terms and Conditions');
            },
            style: ElevatedButton.styleFrom(backgroundColor: _primary),
            child: Text('I Agree', style: GoogleFonts.poppins(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildTermsText(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '1. Acceptance of Terms',
          style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: isDark ? Colors.white : Colors.black),
        ),
        const SizedBox(height: 8),
        Text(
          'By creating an account and using the Findr app, you agree to be bound by these Terms and Conditions.',
          style: GoogleFonts.poppins(fontSize: 13, color: isDark ? Colors.white70 : Colors.black87),
        ),
        const SizedBox(height: 16),
        Text(
          '2. User Responsibilities',
          style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: isDark ? Colors.white : Colors.black),
        ),
        const SizedBox(height: 8),
        Text(
          '• You must provide accurate and complete information\n• You are responsible for maintaining the security of your account\n• You agree to notify us immediately of any unauthorized use\n• You must comply with all applicable laws and regulations',
          style: GoogleFonts.poppins(fontSize: 13, color: isDark ? Colors.white70 : Colors.black87),
        ),
        const SizedBox(height: 16),
        Text(
          '3. Booking and Payments',
          style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: isDark ? Colors.white : Colors.black),
        ),
        const SizedBox(height: 8),
        Text(
          '• All bookings are subject to availability\n• Payments must be made in full at the time of booking\n• Cancellation fees may apply as specified in the booking policy',
          style: GoogleFonts.poppins(fontSize: 13, color: isDark ? Colors.white70 : Colors.black87),
        ),
        const SizedBox(height: 16),
        Text(
          '4. Privacy',
          style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: isDark ? Colors.white : Colors.black),
        ),
        const SizedBox(height: 8),
        Text(
          'Your privacy is important to us. Please review our Privacy Policy to understand how we collect and use your information.',
          style: GoogleFonts.poppins(fontSize: 13, color: isDark ? Colors.white70 : Colors.black87),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: screenHeight * 0.85),
            child: IntrinsicHeight(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: screenHeight * 0.02),

                  Center(
                    child: Image.asset(
                      'assets/images/logofindr.png',
                      height: screenHeight * 0.13,
                    ),
                  ),

                  SizedBox(height: screenHeight * 0.02),

                  Text('Sign Up', style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.w700, color: isDark ? Colors.white : Colors.black)),
                  const SizedBox(height: 4),
                  Text('Create your account', style: GoogleFonts.poppins(fontSize: 14, color: isDark ? Colors.white54 : Colors.grey.shade600)),

                  SizedBox(height: screenHeight * 0.03),

                  // Full Name
                  Text('Full Name', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500, color: isDark ? Colors.white : Colors.black)),
                  const SizedBox(height: 6),

                  TextField(
                    controller: _fullNameController,
                    cursorColor: _primary,
                    style: GoogleFonts.poppins(fontSize: 13, color: isDark ? Colors.white : Colors.black),
                    decoration: InputDecoration(
                      hintText: 'Enter your full name',
                      hintStyle: GoogleFonts.poppins(fontSize: 13, color: isDark ? Colors.white54 : Colors.grey.shade400),
                      prefixIcon: Icon(Icons.person_outline, color: isDark ? Colors.white54 : Colors.grey.shade500, size: 18),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: isDark ? Colors.grey.shade700 : Colors.grey.shade300),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: _primary),
                      ),
                      fillColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                      filled: true,
                    ),
                  ),

                  SizedBox(height: screenHeight * 0.015),

                  // Email
                  Text('Email', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500, color: isDark ? Colors.white : Colors.black)),
                  const SizedBox(height: 6),

                  TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    cursorColor: _primary,
                    style: GoogleFonts.poppins(fontSize: 13, color: isDark ? Colors.white : Colors.black),
                    decoration: InputDecoration(
                      hintText: 'yourname@gmail.com',
                      hintStyle: GoogleFonts.poppins(fontSize: 13, color: isDark ? Colors.white54 : Colors.grey.shade400),
                      prefixIcon: Icon(Icons.mail_outline, color: isDark ? Colors.white54 : Colors.grey.shade500, size: 18),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: isDark ? Colors.grey.shade700 : Colors.grey.shade300),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: _primary),
                      ),
                      fillColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                      filled: true,
                    ),
                  ),

                  SizedBox(height: screenHeight * 0.015),

                  // Mobile Number
                  Text('Mobile Number', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500, color: isDark ? Colors.white : Colors.black)),
                  const SizedBox(height: 6),

                  TextField(
                    controller: _mobileController,
                    keyboardType: TextInputType.phone,
                    cursorColor: _primary,
                    style: GoogleFonts.poppins(fontSize: 13, color: isDark ? Colors.white : Colors.black),
                    decoration: InputDecoration(
                      hintText: '0912 345 6789',
                      hintStyle: GoogleFonts.poppins(fontSize: 13, color: isDark ? Colors.white54 : Colors.grey.shade400),
                      prefixIcon: Icon(Icons.phone_outlined, color: isDark ? Colors.white54 : Colors.grey.shade500, size: 18),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: isDark ? Colors.grey.shade700 : Colors.grey.shade300),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: _primary),
                      ),
                      fillColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                      filled: true,
                    ),
                  ),

                  SizedBox(height: screenHeight * 0.015),

                  // Password
                  Text('Password', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500, color: isDark ? Colors.white : Colors.black)),
                  const SizedBox(height: 6),

                  TextField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    cursorColor: _primary,
                    style: GoogleFonts.poppins(fontSize: 13, color: isDark ? Colors.white : Colors.black),
                    decoration: InputDecoration(
                      hintText: 'Create a password',
                      hintStyle: GoogleFonts.poppins(fontSize: 13, color: isDark ? Colors.white54 : Colors.grey.shade400),
                      prefixIcon: Icon(Icons.lock_outline, color: isDark ? Colors.white54 : Colors.grey.shade500, size: 18),
                      suffixIcon: IconButton(
                        icon: Icon(_obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: isDark ? Colors.white54 : Colors.grey.shade500, size: 18),
                        onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: isDark ? Colors.grey.shade700 : Colors.grey.shade300),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: _primary),
                      ),
                      fillColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                      filled: true,
                    ),
                  ),

                  SizedBox(height: screenHeight * 0.015),

                  // Confirm Password
                  Text('Confirm Password', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500, color: isDark ? Colors.white : Colors.black)),
                  const SizedBox(height: 6),

                  TextField(
                    controller: _confirmPasswordController,
                    obscureText: _obscureConfirmPassword,
                    cursorColor: _primary,
                    style: GoogleFonts.poppins(fontSize: 13, color: isDark ? Colors.white : Colors.black),
                    decoration: InputDecoration(
                      hintText: 'Confirm your password',
                      hintStyle: GoogleFonts.poppins(fontSize: 13, color: isDark ? Colors.white54 : Colors.grey.shade400),
                      prefixIcon: Icon(Icons.lock_outline, color: isDark ? Colors.white54 : Colors.grey.shade500, size: 18),
                      suffixIcon: IconButton(
                        icon: Icon(_obscureConfirmPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: isDark ? Colors.white54 : Colors.grey.shade500, size: 18),
                        onPressed: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: isDark ? Colors.grey.shade700 : Colors.grey.shade300),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: _primary),
                      ),
                      fillColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                      filled: true,
                    ),
                  ),

                  SizedBox(height: screenHeight * 0.02),

                  // Terms and Conditions Checkbox
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Checkbox(
                        value: _isTermsAccepted,
                        onChanged: (value) {
                          setState(() {
                            _isTermsAccepted = value ?? false;
                          });
                        },
                        activeColor: _primary,
                        checkColor: Colors.white,
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _isTermsAccepted = !_isTermsAccepted;
                            });
                          },
                          child: RichText(
                            text: TextSpan(
                              style: GoogleFonts.poppins(fontSize: 12, color: isDark ? Colors.white70 : Colors.black87),
                              children: [
                                const TextSpan(text: 'I agree to the '),
                                TextSpan(
                                  text: 'Terms and Conditions',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: _primary,
                                  ),
                                ),
                                const TextSpan(text: ' and '),
                                TextSpan(
                                  text: 'Privacy Policy',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: _primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  // View Terms Button
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: _showTermsDialog,
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        'View Terms',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: _primary,
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: screenHeight * 0.02),

                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _signUp,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primary,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
                        elevation: 0,
                      ),
                      child: _isLoading
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : Text('Sign Up', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white)),
                    ),
                  ),

                  const Spacer(),

                  Center(
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: RichText(
                        text: TextSpan(
                          style: GoogleFonts.poppins(fontSize: 12, color: isDark ? Colors.white54 : Colors.grey.shade600),
                          children: [
                            const TextSpan(text: 'Already have an account? '),
                            TextSpan(text: 'Sign In', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w700, color: isDark ? Colors.white : Colors.black)),
                          ],
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: screenHeight * 0.02),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}