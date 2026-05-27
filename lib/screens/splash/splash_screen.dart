import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // We use MediaQuery size to make everything proportional and prevent overflow
    final size = MediaQuery.of(context).size;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF2D0A1E), // Top: Deep dark maroon
                Color(0xFF0D0D1A), // Bottom: Very dark navy
              ],
            ),
          ),
          child: Stack(
            children: [
              // 1. Background image card positioned top-right
              Positioned(
                top: 0,
                right: -40, // Let it bleed off right side naturally
                left: size.width * 0.15,
                height: size.height * 0.55,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08),
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(32),
                      bottomRight: Radius.circular(32),
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        'assets/Spalsh.png',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          color: const Color(0xFF1A1A1A), // Dark grey placeholder
                          child: const Icon(
                            Icons.image_not_supported,
                            color: Colors.white24,
                            size: 40,
                          ),
                        ),
                      ),
                      // Frost/overlay effect
                      Container(
                        color: Colors.white.withValues(alpha: 0.08),
                      ),
                    ],
                  ),
                ),
              ),

              // 2. Foreground content utilizing SafeArea and flexible spacers
              SafeArea(
                child: SizedBox(
                  width: double.infinity,
                  child: Column(
                    children: [
                      // Top flexible spacing replaces rigid SizedBox to prevent Overflow
                      const Spacer(flex: 3),
                      
                      // Hanger Icon
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFFB5294E).withValues(alpha: 0.85),
                        ),
                        child: const Icon(
                          Icons.dry_cleaning,
                          color: Colors.white,
                          size: 36,
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      // App Name
                      Text(
                        "Aurelia",
                        style: GoogleFonts.cormorantGaramond(
                          fontWeight: FontWeight.bold,
                          fontSize: 56,
                          color: Colors.white,
                          height: 1.1, // explicit tight height
                        ),
                      ),
                      
                      const SizedBox(height: 4),
                      
                      // Tagline
                      Text(
                        "WEAR YOUR CONFIDENCE",
                        style: GoogleFonts.dmSans(
                          fontWeight: FontWeight.w300,
                          fontSize: 13,
                          color: const Color(0xFFAAAAAA),
                          letterSpacing: 3.0,
                        ),
                      ),
                      
                      // Middle flexible spacing
                      const Spacer(flex: 2),
                      
                      // Description Text
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 40.0),
                        child: Text(
                          "Step into a sanctuary of curated style and soft elegance. Your journey to timeless fashion begins here.",
                          textAlign: TextAlign.center,
                          style: GoogleFonts.dmSans(
                            fontSize: 14,
                            color: const Color(0xFFAAAAAA),
                            height: 1.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      
                      // Primary "Get Started" Button
                      SizedBox(
                        width: size.width * 0.8,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pushReplacementNamed(context, '/login');
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFB5294E),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30), // Pill shape
                            ),
                            elevation: 0,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                "Get Started",
                                style: GoogleFonts.dmSans(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(
                                Icons.arrow_forward,
                                color: Colors.white,
                                size: 20,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      
                      // Page Indicator Dots
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 24,
                            height: 6,
                            decoration: BoxDecoration(
                              color: const Color(0xFFB5294E),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: Color(0xFF4A4A68),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: Color(0xFF4A4A68),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 32), // Minimal safe distance to bottom
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
