import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/routes/app_routes.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  String _selectedFilter = 'All';

  bool get _showPromo => _selectedFilter == 'All' || _selectedFilter == 'Promotions';
  bool get _showOrders => _selectedFilter == 'All' || _selectedFilter == 'Orders';
  bool get _showSystem => _selectedFilter == 'All' || _selectedFilter == 'System';
  
  bool get _hasRecent => _showPromo || _showOrders;
  bool get _hasYesterday => _showSystem || _showPromo;

  @override
  Widget build(BuildContext context) {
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
          'Notifications',
          style: GoogleFonts.dmSans(
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: Theme.of(context).textTheme.titleLarge?.color,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.shopping_bag_outlined, color: Theme.of(context).iconTheme.color),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.cart),
          ),
        ],
      ),
      body: Column(
        children: [
          // ── FILTER CHIPS ROW ──────────────────────────────────────
          SizedBox(
            height: 60,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              children: [
                _buildFilterChip('All', isActive: _selectedFilter == 'All'),
                _buildFilterChip('Promotions', isActive: _selectedFilter == 'Promotions'),
                _buildFilterChip('Orders', isActive: _selectedFilter == 'Orders'),
                _buildFilterChip('System', isActive: _selectedFilter == 'System'),
              ],
            ),
          ),

          // ── NOTIFICATIONS LIST ────────────────────────────────────
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (_hasRecent) _buildSectionLabel('RECENT'),
                if (_showPromo)
                  _buildNotificationItem(
                    icon: Icons.local_offer_outlined,
                    iconColor: const Color(0xFFB5294E),
                    bgColor: const Color(0xFFFFF0F3),
                    title: 'Exclusive Early Access',
                    time: '2M AGO',
                    body: 'Your VIP access to the Spring \'24 Collection is now active. Explore curated luxury essentials.',
                    hasUnread: true,
                    actionLabel: 'SHOP COLLECTION ›',
                  ),
                if (_showOrders)
                  _buildNotificationItem(
                    icon: Icons.inventory_2_outlined,
                    iconColor: const Color(0xFF888888),
                    bgColor: const Color(0xFFF0F0F0),
                    title: 'Order #AL-9920 Delivered',
                    time: '2H AGO',
                    body: 'Your order containing the \'Silk Midi Dress\' has been safely delivered to your concierge.',
                  ),
                
                if (_hasRecent) const SizedBox(height: 24),
                if (_hasYesterday) _buildSectionLabel('YESTERDAY'),
                
                if (_showSystem)
                  _buildNotificationItem(
                    icon: Icons.security,
                    iconColor: const Color(0xFFB5294E),
                    bgColor: const Color(0xFFFFF0F3),
                    title: 'New Login Detected',
                    time: '1D AGO',
                    body: 'A new login was detected from a Safari browser on macOS. If this wasn\'t you, secure your account.',
                    hasUnread: true,
                  ),
                if (_showPromo)
                  _buildNotificationItem(
                    icon: Icons.favorite_outline,
                    iconColor: const Color(0xFF888888),
                    bgColor: const Color(0xFFF0F0F0),
                    title: 'Back in Stock',
                    time: '1D AGO',
                    body: 'The \'Cashmere Blend Overcoat\' you liked is back in stock in your preferred size.',
                  ),

                const SizedBox(height: 16),
                _buildCurationBanner(),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, {bool isActive = false}) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedFilter = label;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isActive ? (Theme.of(context).textTheme.bodyLarge?.color ?? const Color(0xFF1A1A1A)) : Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: GoogleFonts.dmSans(
          fontSize: 13,
          fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
          color: isActive ? (Theme.of(context).brightness == Brightness.dark ? Colors.black : Colors.white) : const Color(0xFF888888),
        ),
      ),
     ),
    );
  }

  Widget _buildSectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        label,
        style: GoogleFonts.dmSans(
          fontWeight: FontWeight.w600,
          fontSize: 11,
          color: const Color(0xFF888888),
          letterSpacing: 1.5,
        ),
      ),
    );
  }

  Widget _buildNotificationItem({
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required String title,
    required String time,
    required String body,
    bool hasUnread = false,
    String? actionLabel,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: bgColor,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: GoogleFonts.dmSans(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: Theme.of(context).textTheme.bodyLarge?.color,
                        ),
                      ),
                    ),
                    Text(
                      time,
                      style: GoogleFonts.dmSans(
                        fontSize: 12,
                        color: const Color(0xFF888888),
                      ),
                    ),
                    if (hasUnread) ...[
                      const SizedBox(width: 6),
                      Container(
                        margin: const EdgeInsets.only(top: 4),
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Color(0xFFB5294E),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: GoogleFonts.dmSans(
                    fontSize: 14,
                    color: const Color(0xFF888888),
                    height: 1.4,
                  ),
                ),
                if (actionLabel != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    actionLabel,
                    style: GoogleFonts.dmSans(
                      fontWeight: FontWeight.w600,
                      fontSize: 11,
                      color: const Color(0xFFB5294E),
                      letterSpacing: 1.2,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurationBanner() {
    return Container(
      width: double.infinity,
      height: 160,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        image: const DecorationImage(
          image: AssetImage('assets/images/banners/banner1.png'),
          fit: BoxFit.cover,
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: Colors.black.withValues(alpha: 0.55),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'CURATION',
              style: GoogleFonts.dmSans(
                fontWeight: FontWeight.w600,
                fontSize: 11,
                color: const Color(0xFFB5294E),
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'This Week\'s Luxury Picks',
              style: GoogleFonts.dmSans(
                fontWeight: FontWeight.bold,
                fontSize: 20,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Hand-selected pieces for your minimalist wardrobe.',
              style: GoogleFonts.dmSans(
                fontSize: 13,
                color: Colors.white.withValues(alpha: 0.8),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
