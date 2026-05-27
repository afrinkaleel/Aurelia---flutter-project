import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/routes/app_routes.dart';
import '../../providers/user_provider.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AppDrawer extends StatelessWidget {
  final String currentRoute;

  const AppDrawer({
    super.key,
    required this.currentRoute,
  });

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final List<Map<String, dynamic>> menuItems = [
      {
        'icon': Icons.home_rounded,
        'label': 'Home',
        'route': AppRoutes.home,
      },
      {
        'icon': Icons.inventory_2_outlined,
        'label': 'My Orders',
        'route': AppRoutes.orderHistory,
      },
      {
        'icon': Icons.favorite,
        'label': 'Wishlist',
        'route': AppRoutes.wishlist,
      },
      {
        'icon': Icons.shopping_cart_outlined,
        'label': 'My Cart',
        'route': AppRoutes.cart,
      },
      {
        'icon': Icons.category_outlined,
        'label': 'Categories',
        'route': AppRoutes.productListing,
      },
      {
        'icon': Icons.notifications_rounded,
        'label': 'Notifications',
        'route': AppRoutes.notifications,
      },
      {
        'icon': Icons.settings_outlined,
        'label': 'Settings',
        'route': '/settings',
      },
      {
        'icon': Icons.help_outline_rounded,
        'label': 'Help & Support',
        'route': AppRoutes.help,
      },
    ];

    return Drawer(
      width: MediaQuery.of(context).size.width * 0.78,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      elevation: 16,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            // ── PROFILE SECTION ─────────────────────────────────────
            Container(
              padding: const EdgeInsets.only(top: 32, left: 24, right: 24, bottom: 24),
              width: double.infinity,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      shape: BoxShape.circle,
                    ),
                    child: CircleAvatar(
                      radius: 36,
                      backgroundColor: Theme.of(context).cardColor,
                      backgroundImage: userProvider.user.imagePath != null
                          ? (userProvider.user.imagePath!.startsWith('http')
                              ? NetworkImage(userProvider.user.imagePath!)
                              : AssetImage(userProvider.user.imagePath!) as ImageProvider)
                          : const AssetImage('assets/images/profile/user.png'),
                      onBackgroundImageError: (_, _) {},
                      child: userProvider.user.imagePath == null
                          ? Icon(Icons.person, size: 40, color: Theme.of(context).iconTheme.color?.withValues(alpha: 0.5))
                          : null,
                    ),
                  ),
                  const SizedBox(height: 16),
                  StreamBuilder<DocumentSnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('users')
                        .doc(FirebaseAuth.instance.currentUser?.uid)
                        .snapshots(),
                    builder: (context, snapshot) {
                      final data = snapshot.data?.data() as Map<String, dynamic>?;
                      final name = data?['displayName'] ??
                          FirebaseAuth.instance.currentUser?.displayName ??
                          'User';
                      final email = data?['email'] ??
                          FirebaseAuth.instance.currentUser?.email ??
                          '';
                      
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: GoogleFonts.dmSans(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: Theme.of(context).textTheme.titleLarge?.color,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            email,
                            style: GoogleFonts.dmSans(
                              fontWeight: FontWeight.w400,
                              fontSize: 13,
                              color: const Color(0xFF888888),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),

            // ── MENU ITEMS ──────────────────────────────────────────
            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.zero,
                itemCount: menuItems.length,
                itemBuilder: (context, index) {
                  final item = menuItems[index];
                  final bool isActive = currentRoute == item['route'];

                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    decoration: BoxDecoration(
                      color: isActive ? const Color(0xFFFFEBEE) : Colors.transparent,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                      leading: Icon(
                        item['icon'],
                        size: 24,
                        color: isActive ? const Color(0xFFB5294E) : Theme.of(context).textTheme.bodyLarge?.color?.withValues(alpha: 0.8),
                      ),
                      title: Text(
                        item['label'],
                        style: GoogleFonts.dmSans(
                          fontSize: 15,
                          fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                          color: isActive ? const Color(0xFFB5294E) : Theme.of(context).textTheme.bodyLarge?.color?.withValues(alpha: 0.8),
                        ),
                      ),
                      onTap: () {
                        Navigator.pop(context); // Close drawer
                        if (currentRoute != item['route']) {
                          // Handle routes that might not exist yet
                          if (item['route'].startsWith('/')) {
                             Navigator.pushNamed(context, item['route']);
                          }
                        }
                      },
                    ),
                  );
                },
              ),
            ),

            const Divider(
              color: Color(0xFFEEEEEE),
              thickness: 1,
              indent: 24,
              endIndent: 24,
            ),

            // ── LOGOUT BUTTON ───────────────────────────────────────
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: InkWell(
                onTap: () {
                  Navigator.pop(context); // Close drawer
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    AppRoutes.login,
                    (route) => false,
                  );
                },
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.logout_rounded,
                        color: Color(0xFFB5294E),
                        size: 24,
                      ),
                      const SizedBox(width: 16),
                      Text(
                        'LOGOUT',
                        style: GoogleFonts.dmSans(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFFB5294E),
                          letterSpacing: 1.2,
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
    );
  }
}
