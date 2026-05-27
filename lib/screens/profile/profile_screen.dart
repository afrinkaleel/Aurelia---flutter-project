import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/user_model.dart';
import '../../core/routes/app_routes.dart';
import '../../widgets/common/app_drawer.dart';
import '../../providers/user_provider.dart';
import '../../services/firestore_service.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:io';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final localUser = userProvider.user;
    final userId = FirebaseAuth.instance.currentUser?.uid;
    final firestoreService = FirestoreService();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      drawer: AppDrawer(currentRoute: AppRoutes.profile),
      body: userId == null
          ? _buildProfileBody(
              context: context,
              name: localUser.name,
              email: localUser.email,
              imagePath: localUser.imagePath,
              orderCount: '0',
              wishlistCount: '0',
            )
          : StreamBuilder<UserModel?>(
              stream: firestoreService.getUserProfileStream(userId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: Color(0xFFB5294E)));
                }
                
                final authUser = FirebaseAuth.instance.currentUser;
                String name = authUser?.displayName ?? 'User';
                String email = authUser?.email ?? '';
                String? imagePath = authUser?.photoURL;
                String orderCount = '0'; // We'd get this from another stream if needed
                String wishlistCount = '0';

                if (snapshot.hasData && snapshot.data != null) {
                  final userModel = snapshot.data!;
                  name = userModel.displayName.isNotEmpty ? userModel.displayName : name;
                  email = userModel.email.isNotEmpty ? userModel.email : email;
                  imagePath = userModel.photoUrl.isNotEmpty ? userModel.photoUrl : imagePath;
                }

                return _buildProfileBody(
                  context: context,
                  name: name,
                  email: email,
                  imagePath: imagePath,
                  orderCount: orderCount,
                  wishlistCount: wishlistCount,
                );
              },
            ),
      bottomNavigationBar: _buildBottomNav(context),
    );
  }

  Widget _buildProfileBody({
    required BuildContext context,
    required String name,
    required String email,
    String? imagePath,
    required String orderCount,
    required String wishlistCount,
  }) {
    return SingleChildScrollView(
      child: Column(
        children: [
          // ── TOP NAVY SECTION ─────────────────────────────────────
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Color(0xFF1C1C2E),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(40),
                    bottomRight: Radius.circular(40),
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(16, 50, 16, 60),
                child: Column(
                  children: [
                    // Top Icons Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Builder(
                          builder: (context) => IconButton(
                            icon: const Icon(Icons.menu_rounded, color: Colors.white),
                            onPressed: () => Scaffold.of(context).openDrawer(),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                        ),
                        Text(
                          'Aurelia',
                          style: GoogleFonts.dmSans(
                            fontWeight: FontWeight.bold,
                            fontSize: 22,
                            color: Colors.white,
                          ),
                        ),
                        const Icon(Icons.shopping_bag_outlined, color: Colors.white),
                      ],
                    ),
                    const SizedBox(height: 20),
                    // Profile Avatar
                    Container(
                      width: 90,
                      height: 90,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFFB5294E), width: 3),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(45),
                        child: imagePath != null
                            ? (kIsWeb 
                               ? Image.network(imagePath, fit: BoxFit.cover) 
                               : Image.file(File(imagePath), fit: BoxFit.cover))
                            : const CircleAvatar(
                                backgroundColor: Colors.grey,
                                child: Icon(Icons.person, color: Colors.white, size: 50),
                              ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      name,
                      style: GoogleFonts.dmSans(
                        fontWeight: FontWeight.bold,
                        fontSize: 22,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      email,
                      style: GoogleFonts.dmSans(
                        fontSize: 13,
                        color: Colors.white.withValues(alpha: 0.7),
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Stats Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildStatPill(orderCount, 'ORDERS'),
                        const SizedBox(width: 16),
                        _buildStatPill(wishlistCount, 'WISHLIST'),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          // ── WHITE MENU CARD ───────────────────────────────────────
          Transform.translate(
            offset: const Offset(0, -32),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(32),
                  topRight: Radius.circular(32),
                ),
              ),
              child: Column(
                children: [
                  _buildMenuItem(
                    icon: Icons.edit_outlined,
                    label: 'Edit Profile',
                    onTap: () => Navigator.pushNamed(context, AppRoutes.profileEdit),
                  ),
                  _buildMenuItem(
                    icon: Icons.inventory_2_outlined,
                    label: 'My Orders',
                    onTap: () => Navigator.pushNamed(context, AppRoutes.orderHistory),
                  ),
                  _buildMenuItem(
                    icon: Icons.location_on_outlined,
                    label: 'Saved Addresses',
                    onTap: () => Navigator.pushNamed(context, AppRoutes.savedAddresses),
                  ),
                  _buildMenuItem(
                    icon: Icons.favorite_outlined,
                    label: 'Wishlist',
                    onTap: () => Navigator.pushNamed(context, AppRoutes.wishlist),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Divider(color: Color(0xFFEEEEEE)),
                  ),
                  _buildMenuItem(
                    icon: Icons.notifications_outlined,
                    label: 'Notifications',
                    onTap: () => Navigator.pushNamed(context, AppRoutes.notifications),
                  ),
                  _buildMenuItem(
                    icon: Icons.help_outline,
                    label: 'Help',
                    onTap: () => Navigator.pushNamed(context, AppRoutes.help),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Divider(color: Color(0xFFEEEEEE)),
                  ),
                  
                  // Temporary button to update Image URLs
                  ElevatedButton(
                    onPressed: () async {
                      await FirestoreService().updateProductImageUrls();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Image URLs updated!')),
                        );
                      }
                    },
                    child: const Text('Update Product Images'),
                  ),

                  // Logout Row
                  InkWell(
                    onTap: () async {
                      await FirebaseAuth.instance.signOut();
                      if (context.mounted) {
                        Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (route) => false);
                      }
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
                      child: Row(
                        children: [
                          const Icon(Icons.logout, color: Color(0xFFB5294E), size: 22),
                          const SizedBox(width: 16),
                          Text(
                            'Logout',
                            style: GoogleFonts.dmSans(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: const Color(0xFFB5294E),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatPill(String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: GoogleFonts.dmSans(
              fontWeight: FontWeight.bold,
              fontSize: 20,
              color: Colors.white,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.dmSans(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: Colors.white.withValues(alpha: 0.7),
              letterSpacing: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: Color(0xFFFFF0F3),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: const Color(0xFFB5294E), size: 22),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.dmSans(
                  fontWeight: FontWeight.w500,
                  fontSize: 16,
                  color: const Color(0xFF1A1A1A),
                ),
              ),
            ),
            const Icon(Icons.chevron_right, color: Color(0xFFAAAAAA), size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNav(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: 3,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: const Color(0xFFB5294E),
        unselectedItemColor: const Color(0xFF888888),
        showSelectedLabels: false,
        showUnselectedLabels: false,
        onTap: (index) {
          if (index == 3) return;
          switch (index) {
            case 0:
              Navigator.pushReplacementNamed(context, AppRoutes.home);
              break;
            case 1:
              Navigator.pushReplacementNamed(context, AppRoutes.productListing);
              break;
            case 2:
              Navigator.pushReplacementNamed(context, AppRoutes.cart);
              break;
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.search), activeIcon: Icon(Icons.search), label: 'Search'),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_bag_outlined), activeIcon: Icon(Icons.shopping_bag), label: 'Cart'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}
