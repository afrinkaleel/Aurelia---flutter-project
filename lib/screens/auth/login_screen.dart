import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _obscurePassword = true;
  bool _isLoading = false;
  bool _isGoogleLoading = false;
  bool _isLoginButtonEnabled = false;
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _emailController.addListener(_updateButtonState);
    _passwordController.addListener(_updateButtonState);
  }

  void _updateButtonState() {
    final isEnabled = _emailController.text.trim().isNotEmpty &&
        _passwordController.text.trim().isNotEmpty;

    if (isEnabled != _isLoginButtonEnabled) {
      setState(() {
        _isLoginButtonEnabled = isEnabled;
      });
    }
  }

  @override
  void dispose() {
    _emailController.removeListener(_updateButtonState);
    _passwordController.removeListener(_updateButtonState);
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showForgotPasswordDialog() {
    final TextEditingController resetEmailController = TextEditingController();
    bool isResetting = false;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              title: Text(
                'Reset Password',
                style: GoogleFonts.dmSans(fontWeight: FontWeight.bold),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Enter your email address to receive a password reset link.',
                    style: GoogleFonts.dmSans(fontSize: 14, color: const Color(0xFF888888)),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    height: 56,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F5F5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Center(
                      child: TextField(
                        controller: resetEmailController,
                        style: GoogleFonts.dmSans(fontSize: 14, color: const Color(0xFF1A1A1A)),
                        decoration: InputDecoration(
                          hintText: "Email Address",
                          hintStyle: GoogleFonts.dmSans(fontSize: 14, color: const Color(0xFFAAAAAA)),
                          border: InputBorder.none,
                        ),
                        keyboardType: TextInputType.emailAddress,
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('Cancel', style: GoogleFonts.dmSans(color: const Color(0xFF888888))),
                ),
                isResetting
                    ? const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.0),
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFFB5294E)),
                        ),
                      )
                    : TextButton(
                        onPressed: () async {
                          final email = resetEmailController.text.trim();
                          if (email.isEmpty) return;

                          setDialogState(() => isResetting = true);
                          final error = await AuthService().sendPasswordResetEmail(email);
                          if (!context.mounted) return;
                          
                          Navigator.pop(context); // close dialog
                          
                          if (error == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Reset email sent"),
                                backgroundColor: Colors.green,
                              ),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(error),
                                backgroundColor: const Color(0xFFB5294E),
                              ),
                            );
                          }
                        },
                        child: Text('Send Link', style: GoogleFonts.dmSans(color: const Color(0xFFB5294E), fontWeight: FontWeight.bold)),
                      ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFF1C1C2E), // Dark background behind image
        body: Stack(
          children: [
            // 1. Top Section - Full width image area
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: size.height * 0.45, // Underlaps the white card slightly
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    'assets/login1.png',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: const Color(0xFF1C1C2E), // dark grey fallback constraint
                      child: const Center(
                        child: Icon(Icons.image_not_supported, color: Colors.white24, size: 50),
                      ),
                    ),
                  ),
                  // Dark overlay on image
                  Container(
                    color: Colors.black.withValues(alpha: 0.45),
                  ),
                  // Text overlay
                  SafeArea(
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            "Welcome Back",
                            style: GoogleFonts.cormorantGaramond(
                              fontWeight: FontWeight.bold,
                              fontSize: 38,
                              color: Colors.white,
                              height: 1.1,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            "ENTER THE SANCTUARY OF STYLE",
                            style: GoogleFonts.dmSans(
                              fontWeight: FontWeight.w300,
                              fontSize: 11,
                              color: Colors.white,
                              letterSpacing: 2.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // 2. Bottom Section - White container slides over
            Positioned.fill(
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                child: Column(
                  children: [
                    SizedBox(height: size.height * 0.4), // 40% height exactly as requested
                    Container(
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(32),
                          topRight: Radius.circular(32),
                        ),
                      ),
                      constraints: BoxConstraints(
                        minHeight: size.height * 0.6,
                      ),
                      padding: const EdgeInsets.only(top: 28, left: 32, right: 32, bottom: 40),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Heading
                          Text(
                            "Login",
                            style: GoogleFonts.dmSans(
                              fontWeight: FontWeight.bold,
                              fontSize: 28,
                              color: const Color(0xFF1A1A1A),
                            ),
                          ),
                          const SizedBox(height: 6),
                          // Subtitle
                          Text(
                            "Please sign in to continue your journey.",
                            style: GoogleFonts.dmSans(
                              fontWeight: FontWeight.normal,
                              fontSize: 14,
                              color: const Color(0xFF888888),
                            ),
                          ),
                          const SizedBox(height: 28),

                          // Field 1 - Email
                          Container(
                            height: 56,
                            margin: const EdgeInsets.only(bottom: 16),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF5F5F5),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                const SizedBox(width: 16),
                                const Icon(Icons.mail_outline, color: Color(0xFF888888), size: 22),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: TextField(
                                    controller: _emailController,
                                    style: GoogleFonts.dmSans(fontSize: 14, color: const Color(0xFF1A1A1A)),
                                    decoration: InputDecoration(
                                      hintText: "Email Address",
                                      hintStyle: GoogleFonts.dmSans(fontSize: 14, color: const Color(0xFFAAAAAA)),
                                      border: InputBorder.none,
                                    ),
                                    keyboardType: TextInputType.emailAddress,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Field 2 - Password
                          Container(
                            height: 56,
                            margin: const EdgeInsets.only(bottom: 16), // Overridden visually by forgot password margin below
                            decoration: BoxDecoration(
                              color: const Color(0xFFF5F5F5),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                const SizedBox(width: 16),
                                const Icon(Icons.lock_outline, color: Color(0xFF888888), size: 22),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: TextField(
                                    controller: _passwordController,
                                    obscureText: _obscurePassword,
                                    style: GoogleFonts.dmSans(fontSize: 14, color: const Color(0xFF1A1A1A)),
                                    decoration: InputDecoration(
                                      hintText: "Password",
                                      hintStyle: GoogleFonts.dmSans(fontSize: 14, color: const Color(0xFFAAAAAA)),
                                      border: InputBorder.none,
                                    ),
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      _obscurePassword = !_obscurePassword;
                                    });
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.only(left: 12, right: 16),
                                    color: Colors.transparent, // expand tap target safely
                                    child: Icon(
                                      _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                                      color: const Color(0xFF888888),
                                      size: 22,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Forgot Password
                          Align(
                            alignment: Alignment.centerRight,
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 24.0),
                              child: GestureDetector(
                                onTap: _showForgotPasswordDialog,
                                child: Text(
                                  "Forgot Password?",
                                  style: GoogleFonts.dmSans(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xFFB5294E),
                                  ),
                                ),
                              ),
                            ),
                          ),

                          GestureDetector(
                            onTap: _isLoginButtonEnabled && !_isLoading && !_isGoogleLoading
                                ? () async {
                                    setState(() => _isLoading = true);
                                    
                                    final error = await AuthService().signInWithEmailAndPassword(
                                      _emailController.text.trim(),
                                      _passwordController.text.trim(),
                                    );
                                    
                                    if (!mounted) return;
                                    setState(() => _isLoading = false);

                                    if (error == null) {
                                      Navigator.pushReplacementNamed(context, '/home');
                                    } else {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(error),
                                          backgroundColor: const Color(0xFFB5294E),
                                        ),
                                      );
                                    }
                                  }
                                : null,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              width: double.infinity,
                              height: 56,
                              decoration: BoxDecoration(
                                color: _isLoginButtonEnabled
                                    ? const Color(0xFFB5294E)
                                    : const Color(0xFFCCCCCC),
                                borderRadius: BorderRadius.circular(30),
                              ),
                              child: Center(
                                child: _isLoading
                                    ? const SizedBox(
                                        width: 24,
                                        height: 24,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2.5,
                                        ),
                                      )
                                    : Text(
                                        'Login',
                                        style: GoogleFonts.dmSans(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white.withValues(
                                              alpha: _isLoginButtonEnabled
                                                  ? 1.0
                                                  : 0.6),
                                        ),
                                      ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 24),

                          // OR Divider
                          Row(
                            children: [
                              const Expanded(
                                child: Divider(
                                  color: Color(0xFFEEEEEE),
                                  thickness: 1,
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                                child: Text(
                                  "OR",
                                  style: GoogleFonts.dmSans(
                                    fontSize: 12,
                                    color: const Color(0xFF888888),
                                  ),
                                ),
                              ),
                              const Expanded(
                                child: Divider(
                                  color: Color(0xFFEEEEEE),
                                  thickness: 1,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 24),

                          // Continue with Google Button
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: OutlinedButton(
                              onPressed: _isLoading || _isGoogleLoading
                                  ? null
                                  : () async {
                                      setState(() => _isGoogleLoading = true);
                                      final error = await AuthService().signInWithGoogle();
                                      if (!mounted) return;
                                      setState(() => _isGoogleLoading = false);

                                      if (error == null) {
                                        Navigator.pushReplacementNamed(context, '/home');
                                      } else {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text(error),
                                            backgroundColor: const Color(0xFFB5294E),
                                          ),
                                        );
                                      }
                                    },
                              style: OutlinedButton.styleFrom(
                                backgroundColor: Colors.white,
                                side: const BorderSide(color: Color(0xFFEEEEEE), width: 1),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30),
                                ),
                                elevation: 0,
                              ),
                              child: _isGoogleLoading
                                  ? const SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(
                                        color: Color(0xFFB5294E),
                                        strokeWidth: 2.5,
                                      ),
                                    )
                                  : Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        // Fake "Colored G" to strictly avoid external backend HTTP requests for images
                                        RichText(
                                          text: const TextSpan(
                                            style: TextStyle(
                                              fontSize: 20,
                                              fontWeight: FontWeight.bold,
                                              fontFamily: 'Arial',
                                            ),
                                            children: [
                                              TextSpan(text: 'G', style: TextStyle(color: Color(0xFF4285F4))),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Text(
                                          "Continue with Google",
                                          style: GoogleFonts.dmSans(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w500, // Medium equivalent
                                            color: const Color(0xFF1A1A1A),
                                          ),
                                        ),
                                      ],
                                    ),
                            ),
                          ),

                          const SizedBox(height: 20), // 20px Margin as requested

                          // Bottom Sign Up Link
                          Center(
                            child: GestureDetector(
                              onTap: () {
                                Navigator.pushNamed(context, '/register'); 
                              },
                              child: RichText(
                                text: TextSpan(
                                  style: GoogleFonts.dmSans(fontSize: 14),
                                  children: [
                                    const TextSpan(
                                      text: "Don't have an account? ",
                                      style: TextStyle(color: Color(0xFF888888)),
                                    ),
                                    const TextSpan(
                                      text: "Sign Up",
                                      style: TextStyle(
                                        color: Color(0xFFB5294E),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
