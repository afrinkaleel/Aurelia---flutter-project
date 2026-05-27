import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/auth_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _agreedToTerms = false;
  bool _isLoading = false;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFF1C1C2E),
        body: Stack(
          children: [
            // ── TOP IMAGE SECTION ─────────────────────────────────────
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: size.height * 0.38,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    'assets/Registration .png',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: const Color(0xFF1C1C2E),
                      child: const Center(
                        child: Icon(Icons.image_not_supported,
                            color: Colors.white24, size: 50),
                      ),
                    ),
                  ),
                  // Dark overlay
                  Container(color: Colors.black.withValues(alpha: 0.50)),
                  // Centered text overlay
                  SafeArea(
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            "AURELIA",
                            style: GoogleFonts.dmSans(
                              fontWeight: FontWeight.bold,
                              fontSize: 22,
                              color: Colors.white,
                              letterSpacing: 6.0,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "THE DIGITAL CURATOR",
                            style: GoogleFonts.dmSans(
                              fontWeight: FontWeight.w300,
                              fontSize: 11,
                              color: Colors.white.withValues(alpha: 0.8),
                              letterSpacing: 3.0,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── BOTTOM WHITE CARD ──────────────────────────────────────
            Positioned.fill(
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                child: Column(
                  children: [
                    SizedBox(height: size.height * 0.33),
                    Container(
                      width: double.infinity,
                      constraints: BoxConstraints(minHeight: size.height * 0.67),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(32),
                          topRight: Radius.circular(32),
                        ),
                      ),
                      padding: const EdgeInsets.only(
                          top: 24, left: 28, right: 28, bottom: 40),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Heading
                          Text(
                            "Create Account",
                            style: GoogleFonts.dmSans(
                              fontWeight: FontWeight.bold,
                              fontSize: 26,
                              color: const Color(0xFF1A1A1A),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            "Join our curated world of luxury and elegance.",
                            style: GoogleFonts.dmSans(
                              fontWeight: FontWeight.normal,
                              fontSize: 14,
                              color: const Color(0xFF888888),
                            ),
                          ),
                          const SizedBox(height: 24),

                          // ── FULL NAME ──
                          _fieldLabel("FULL NAME"),
                          const SizedBox(height: 6),
                          _inputField(
                            controller: _nameController,
                            hint: "Enter your full name",
                            icon: Icons.person_outline,
                          ),

                          // ── EMAIL ──
                          _fieldLabel("EMAIL ADDRESS"),
                          const SizedBox(height: 6),
                          _inputField(
                            controller: _emailController,
                            hint: "name@example.com",
                            icon: Icons.mail_outline,
                            inputType: TextInputType.emailAddress,
                          ),

                          // ── PASSWORD ──
                          _fieldLabel("PASSWORD"),
                          const SizedBox(height: 6),
                          _passwordField(
                            controller: _passwordController,
                            hint: "••••••••",
                            obscure: _obscurePassword,
                            onToggle: () => setState(
                                () => _obscurePassword = !_obscurePassword),
                          ),

                          // ── CONFIRM PASSWORD ──
                          _fieldLabel("CONFIRM PASSWORD"),
                          const SizedBox(height: 6),
                          _passwordField(
                            controller: _confirmController,
                            hint: "••••••••",
                            obscure: _obscureConfirm,
                            onToggle: () => setState(
                                () => _obscureConfirm = !_obscureConfirm),
                          ),

                          // ── CHECKBOX ──
                          const SizedBox(height: 8),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: 24,
                                height: 24,
                                child: Checkbox(
                                  value: _agreedToTerms,
                                  onChanged: (val) =>
                                      setState(() => _agreedToTerms = val ?? false),
                                  activeColor: const Color(0xFFB5294E),
                                  side: const BorderSide(
                                      color: Color(0xFFB5294E), width: 1.5),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(4)),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: RichText(
                                  text: TextSpan(
                                    style: GoogleFonts.dmSans(
                                        fontSize: 13,
                                        color: const Color(0xFF888888)),
                                    children: const [
                                      TextSpan(text: "I agree to the "),
                                      TextSpan(
                                        text: "Terms of Service",
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF1A1A1A)),
                                      ),
                                      TextSpan(text: " and "),
                                      TextSpan(
                                        text: "Privacy Policy",
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF1A1A1A)),
                                      ),
                                      TextSpan(text: "."),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),

                          // ── CREATE ACCOUNT BUTTON ──
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : () async {
                                if (!_agreedToTerms) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Please agree to Terms and Privacy Policy'), backgroundColor: Color(0xFFB5294E)),
                                  );
                                  return;
                                }
                                if (_passwordController.text != _confirmController.text) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Passwords do not match'), backgroundColor: Color(0xFFB5294E)),
                                  );
                                  return;
                                }
                                if (_emailController.text.trim().isEmpty || _passwordController.text.isEmpty) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Please fill all fields'), backgroundColor: Color(0xFFB5294E)),
                                  );
                                  return;
                                }

                                setState(() => _isLoading = true);

                                final error = await AuthService().registerWithEmailAndPassword(
                                  _emailController.text.trim(),
                                  _passwordController.text.trim(),
                                );

                                if (!mounted) return;
                                setState(() => _isLoading = false);

                                if (error == null) {
                                  Navigator.pushReplacementNamed(context, '/home');
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(error), backgroundColor: const Color(0xFFB5294E)),
                                  );
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFB5294E),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30),
                                ),
                                elevation: 0,
                                disabledBackgroundColor: const Color(0xFFCCCCCC),
                              ),
                              child: _isLoading 
                                ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                                : Text(
                                    "Create Account",
                                    style: GoogleFonts.dmSans(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                            ),
                          ),

                          const SizedBox(height: 20),

                          // ── BOTTOM LOGIN LINK ──
                          Center(
                            child: GestureDetector(
                              onTap: () => Navigator.pop(context),
                              child: RichText(
                                text: TextSpan(
                                  style: GoogleFonts.dmSans(fontSize: 14),
                                  children: const [
                                    TextSpan(
                                      text: "Already have an account? ",
                                      style:
                                          TextStyle(color: Color(0xFF888888)),
                                    ),
                                    TextSpan(
                                      text: "Login",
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

                          const SizedBox(height: 24),

                          // ── OR DIVIDER ──
                          Row(
                            children: [
                              const Expanded(
                                  child: Divider(
                                      color: Color(0xFFEEEEEE), thickness: 1)),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12.0),
                                child: Text(
                                  "OR REGISTER WITH",
                                  style: GoogleFonts.dmSans(
                                    fontSize: 11,
                                    color: const Color(0xFF888888),
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                              const Expanded(
                                  child: Divider(
                                      color: Color(0xFFEEEEEE), thickness: 1)),
                            ],
                          ),

                          const SizedBox(height: 20),

                          // ── SOCIAL ICON PLACEHOLDERS ──
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // Google "G" circle
                              Container(
                                width: 52,
                                height: 52,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                      color: const Color(0xFFEEEEEE), width: 1),
                                  color: Colors.white,
                                ),
                                child: const Center(
                                  child: Text(
                                    "G",
                                    style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF4285F4),
                                      fontFamily: 'Arial',
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 20),
                              // Apple / second social circle
                              Container(
                                width: 52,
                                height: 52,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                      color: const Color(0xFFEEEEEE), width: 1),
                                  color: Colors.white,
                                ),
                                child: const Center(
                                  child: Icon(Icons.apple,
                                      size: 26, color: Color(0xFF1A1A1A)),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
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

  // ── HELPERS ──────────────────────────────────────────────────────────

  Widget _fieldLabel(String label) {
    return Text(
      label,
      style: GoogleFonts.dmSans(
        fontWeight: FontWeight.bold,
        fontSize: 11,
        letterSpacing: 1.5,
        color: const Color(0xFF888888),
      ),
    );
  }

  Widget _inputField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType inputType = TextInputType.text,
  }) {
    return Container(
      height: 56,
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const SizedBox(width: 16),
          Icon(icon, color: const Color(0xFF888888), size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: inputType,
              style: GoogleFonts.dmSans(
                  fontSize: 14, color: const Color(0xFF1A1A1A)),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: GoogleFonts.dmSans(
                    fontSize: 14, color: const Color(0xFFAAAAAA)),
                border: InputBorder.none,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _passwordField({
    required TextEditingController controller,
    required String hint,
    required bool obscure,
    required VoidCallback onToggle,
  }) {
    return Container(
      height: 56,
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const SizedBox(width: 16),
          const Icon(Icons.lock_outline,
              color: Color(0xFF888888), size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: controller,
              obscureText: obscure,
              style: GoogleFonts.dmSans(
                  fontSize: 14, color: const Color(0xFF1A1A1A)),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: GoogleFonts.dmSans(
                    fontSize: 14, color: const Color(0xFFAAAAAA)),
                border: InputBorder.none,
              ),
            ),
          ),
          GestureDetector(
            onTap: onToggle,
            child: Container(
              padding: const EdgeInsets.only(left: 12, right: 16),
              color: Colors.transparent,
              child: Icon(
                obscure
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                color: const Color(0xFF888888),
                size: 22,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
