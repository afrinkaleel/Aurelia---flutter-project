import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/routes/app_routes.dart';
import '../../providers/user_provider.dart';
import '../../providers/settings_provider.dart';
import '../../core/localization/app_localizations.dart';
import '../../models/user_profile.dart';
import 'dart:io';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final settingsProvider = context.watch<SettingsProvider>();
    final user = userProvider.user;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Theme.of(context).iconTheme.color, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          AppLocalizations.of(context).translate('settings'),
          style: GoogleFonts.dmSans(
            fontWeight: FontWeight.w500,
            fontSize: 18,
            color: Theme.of(context).textTheme.titleLarge?.color,
          ),
        ),
        centerTitle: false,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Center(
              child: Text(
                'Aurelia Luxe',
                style: GoogleFonts.dmSans(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Theme.of(context).textTheme.titleLarge?.color,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(left: 16, right: 16, top: 8, bottom: 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── SECTION 1: PROFILE CARD ───────────────────────────────
            _buildProfileCard(user),

            // ── SECTION 2: ACCOUNT ────────────────────────────────────
            _buildSectionLabel(AppLocalizations.of(context).translate('profile').toUpperCase()),
            _buildSettingsCard([
              _buildSettingsItem(
                icon: Icons.person_outline_rounded,
                label: 'Personal Information',
                onTap: () => Navigator.pushNamed(context, AppRoutes.profileEdit),
              ),
              _buildSettingsItem(
                icon: Icons.history_rounded,
                label: AppLocalizations.of(context).translate('my_orders'),
                isLast: true,
                onTap: () => Navigator.pushNamed(context, AppRoutes.orderHistory),
              ),
            ]),

            // ── SECTION 3: APP SETTINGS ───────────────────────────────
            _buildSectionLabel('APP SETTINGS'),
            _buildSettingsCard([
              _buildSettingsItem(
                icon: Icons.language_rounded,
                label: AppLocalizations.of(context).translate('language'),
                trailingText: settingsProvider.language,
                showChevron: false,
                onTap: () => _showLanguagePicker(settingsProvider),
              ),
              _buildSettingsItem(
                icon: Icons.currency_exchange_rounded,
                label: AppLocalizations.of(context).translate('currency'),
                trailingText: settingsProvider.currencyCode,
                showChevron: false,
                onTap: () => _showCurrencyPicker(settingsProvider),
              ),
              _buildSettingsItem(
                icon: Icons.dark_mode_outlined,
                label: AppLocalizations.of(context).translate('dark_mode'),
                showChevron: false,
                isLast: true,
                trailingWidget: Switch(
                  value: settingsProvider.isDarkMode,
                  onChanged: (val) {
                    settingsProvider.toggleDarkMode(val);
                  },
                  activeThumbColor: Colors.white,
                  activeTrackColor: const Color(0xFFB5294E),
                  inactiveThumbColor: Colors.white,
                  inactiveTrackColor: const Color(0xFFCCCCCC),
                ),
              ),
            ]),

            // ── SECTION 4: SECURITY ───────────────────────────────────
            _buildSectionLabel('SECURITY'),
            _buildSettingsCard([
              _buildSettingsItem(
                icon: Icons.lock_outline_rounded,
                label: 'Change Password',
                isLast: true,
                onTap: () => _showChangePasswordDialog(),
              ),
            ]),

            // ── SECTION 5: LEGAL ──────────────────────────────────────
            _buildSectionLabel('LEGAL'),
            _buildSettingsCard([
              _buildSettingsItem(
                icon: Icons.shield_outlined,
                label: 'Privacy Policy',
                onTap: () => _showPolicySheet('Privacy Policy'),
              ),
              _buildSettingsItem(
                icon: Icons.description_outlined,
                label: 'Terms of Service',
                isLast: true,
                onTap: () => _showPolicySheet('Terms of Service'),
              ),
            ]),

            // ── SIGN OUT BUTTON ───────────────────────────────────────
            const SizedBox(height: 8),
            Center(
              child: TextButton(
                onPressed: () => _showSignOutDialog(),
                child: Text(
                  AppLocalizations.of(context).translate('logout'),
                  style: GoogleFonts.dmSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFFB5294E),
                    letterSpacing: 1.5,
                  ),
                ),
              ),
            ),

            // ── VERSION TEXT ──────────────────────────────────────────
            const SizedBox(height: 12),
            Center(
              child: Text(
                'VERSION 2.4.0 (AURELIA LUXE OS)',
                style: GoogleFonts.dmSans(
                  fontSize: 10,
                  color: const Color(0xFFCCCCCC),
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  // ── HELPER WIDGETS ────────────────────────────────────────────────────

  Widget _buildProfileCard(UserProfile user) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
              color: Color(0xFFF5F5F5),
              shape: BoxShape.circle,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(32),
              child: user.imagePath != null
                  ? Image.file(File(user.imagePath!), fit: BoxFit.cover)
                  : const CircleAvatar(
                      radius: 32,
                      backgroundColor: Color(0xFFF5F5F5),
                      child: Icon(Icons.person, size: 36, color: Color(0xFF888888)),
                    ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.name,
                  style: GoogleFonts.dmSans(
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                    color: Theme.of(context).textTheme.titleLarge?.color,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  user.email,
                  style: GoogleFonts.dmSans(
                    fontSize: 13,
                    color: const Color(0xFF888888),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFE8EE),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFB5294E), width: 1),
                  ),
                  child: Text(
                    'PLATINUM MEMBER',
                    style: GoogleFonts.dmSans(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFFB5294E),
                      letterSpacing: 1.0,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 10, top: 8),
      child: Text(
        label,
        style: GoogleFonts.dmSans(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: const Color(0xFF888888),
          letterSpacing: 1.5,
        ),
      ),
    );
  }

  Widget _buildSettingsCard(List<Widget> items) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      margin: const EdgeInsets.only(bottom: 24),
      child: Column(children: items),
    );
  }

  Widget _buildSettingsItem({
    required IconData icon,
    required String label,
    String? trailingText,
    bool showChevron = true,
    Widget? trailingWidget,
    VoidCallback? onTap,
    bool isLast = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: isLast
              ? BorderSide.none
              : const BorderSide(color: Color(0xFFF0F0F0), width: 1),
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 20, color: const Color(0xFF2D3A4A)),
        ),
        title: Text(
          label,
          style: GoogleFonts.dmSans(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: Theme.of(context).textTheme.bodyLarge?.color,
          ),
        ),
        trailing: trailingWidget ??
            (trailingText != null
                ? Text(
                    trailingText,
                    style: GoogleFonts.dmSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFFB5294E),
                    ),
                  )
                : showChevron
                    ? const Icon(Icons.chevron_right, color: Color(0xFFCCCCCC), size: 22)
                    : null),
        onTap: onTap ?? () {},
      ),
    );
  }

  // ── DIALOGS & PICKERS ─────────────────────────────────────────────────

  void _showLanguagePicker(SettingsProvider settingsProvider) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select Language',
              style: GoogleFonts.dmSans(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).textTheme.titleLarge?.color,
              ),
            ),
            const SizedBox(height: 16),
            ...['English', 'Spanish', 'French', 'German'].map(
              (lang) => ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(lang, style: GoogleFonts.dmSans(fontSize: 15, color: Theme.of(context).textTheme.bodyLarge?.color)),
                trailing: settingsProvider.language == lang ? const Icon(Icons.check_circle, color: Color(0xFFB5294E)) : null,
                onTap: () {
                  settingsProvider.setLanguage(lang);
                  Navigator.pop(context);
                },
              ),
            ),
          ],
        ),
      ),
    ),
  );
  }

  void _showCurrencyPicker(SettingsProvider settingsProvider) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select Currency',
              style: GoogleFonts.dmSans(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).textTheme.titleLarge?.color,
              ),
            ),
            const SizedBox(height: 16),
            ...['LKR', 'USD', 'EUR', 'GBP', 'AED'].map(
              (curr) => ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(curr, style: GoogleFonts.dmSans(fontSize: 15, color: Theme.of(context).textTheme.bodyLarge?.color)),
                trailing: settingsProvider.currencyCode == curr ? const Icon(Icons.check_circle, color: Color(0xFFB5294E)) : null,
                onTap: () {
                  settingsProvider.setCurrency(curr);
                  Navigator.pop(context);
                },
              ),
            ),
          ],
        ),
      ),
    ),
  );
  }

  void _showChangePasswordDialog() {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock_reset_outlined, size: 48, color: Color(0xFFB5294E)),
              const SizedBox(height: 16),
              Text(
                'Change Password',
                style: GoogleFonts.dmSans(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                  color: const Color(0xFF1A1A1A),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'This feature will be available after Firebase integration.',
                style: GoogleFonts.dmSans(fontSize: 14, color: const Color(0xFF888888)),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFB5294E),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    elevation: 0,
                  ),
                  child: Text(
                    'Got it',
                    style: GoogleFonts.dmSans(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                      color: Colors.white,
                    ),
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  void _showPolicySheet(String title) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.95,
        minChildSize: 0.5,
        expand: false,
        builder: (_, controller) => SingleChildScrollView(
          controller: controller,
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(color: const Color(0xFFEEEEEE), borderRadius: BorderRadius.circular(2)),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                title,
                style: GoogleFonts.dmSans(
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                  color: const Color(0xFF1A1A1A),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Last updated: Jan 2025',
                style: TextStyle(fontSize: 12, color: Color(0xFF888888)),
              ),
              const SizedBox(height: 16),
              Text(
                title == 'Privacy Policy'
                    ? "Aurelia collects and processes your personal data to provide our fashion retail services. We respect your privacy and are committed to protecting your personal information.\n\nData We Collect:\n• Name and email address\n• Delivery addresses\n• Order history\n• Payment information\n\nHow We Use Your Data:\n• Processing your orders\n• Sending order updates\n• Improving our services\n• Personalizing your experience\n\nYour data is never sold to third parties. You may request deletion of your data at any time by contacting our support."
                    : "By using Aurelia, you agree to our terms and conditions.\n\n1. Account Responsibility\nYou are responsible for maintaining the security of your account.\n\n2. Orders & Payments\nAll orders are subject to availability. We reserve the right to cancel orders that violate our policies.\n\n3. Returns & Refunds\nItems may be returned within 30 days of delivery in original condition.\n\n4. Intellectual Property\nAll content on Aurelia is protected by copyright law.",
                style: GoogleFonts.dmSans(fontSize: 14, color: const Color(0xFF888888), height: 1.6),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSignOutDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Sign Out',
          style: GoogleFonts.dmSans(fontWeight: FontWeight.bold, fontSize: 18, color: const Color(0xFF1A1A1A)),
        ),
        content: Text(
          'Are you sure you want to sign out?',
          style: GoogleFonts.dmSans(fontSize: 14, color: const Color(0xFF888888)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: GoogleFonts.dmSans(fontWeight: FontWeight.w600, color: const Color(0xFF888888)),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushNamedAndRemoveUntil(
                context,
                AppRoutes.login,
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFB5294E),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              elevation: 0,
            ),
            child: Text(
              'Sign Out',
              style: GoogleFonts.dmSans(fontWeight: FontWeight.w600, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: 4,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        selectedItemColor: const Color(0xFFB5294E),
        unselectedItemColor: const Color(0xFF888888),
        showSelectedLabels: false,
        showUnselectedLabels: false,
        onTap: (index) {
          if (index == 4) return;
          switch (index) {
            case 0:
              Navigator.pushReplacementNamed(context, AppRoutes.home);
              break;
            case 1:
              Navigator.pushReplacementNamed(context, AppRoutes.productListing);
              break;
            case 2:
              Navigator.pushReplacementNamed(context, AppRoutes.productListing);
              break;
            case 3:
              Navigator.pushReplacementNamed(context, AppRoutes.cart);
              break;
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.storefront_outlined), label: 'Shop'),
          BottomNavigationBarItem(icon: Icon(Icons.explore_outlined), label: 'Discover'),
          BottomNavigationBarItem(icon: Icon(Icons.search_outlined), label: 'Search'),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_bag_outlined), label: 'Cart'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person_rounded), label: 'Profile'),
        ],
      ),
    );
  }
}
