import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/routes/app_routes.dart';
import '../../widgets/common/app_drawer.dart';
import '../../widgets/common/product_image.dart';
import '../../core/localization/app_localizations.dart';
import '../../providers/settings_provider.dart';
import '../../core/constants/app_products.dart';
import '../../providers/user_provider.dart';
import '../../models/product_model.dart';
import '../../services/firestore_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentNavIndex = 0;
  final List<bool> _favorited = [false, true, false, false];
  int _selectedCategory = 0; // 0=All, 1=Men, 2=Women, 3=Kids
  final TextEditingController _searchController = TextEditingController();

  final List<String> _categories = ['All', 'Men', 'Women', 'Kids'];
  final List<String> _categoryRouteArgs = ['All', 'Men', 'Women', 'Kids'];

  final FirestoreService _firestoreService = FirestoreService();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onNavTap(int index) {
    setState(() => _currentNavIndex = index);
    switch (index) {
      case 1:
        Navigator.pushNamed(context, '/product-listing', arguments: 'All');
        break;
      case 2:
        Navigator.pushNamed(context, '/cart');
        break;
      case 3:
        Navigator.pushNamed(context, '/profile');
        break;
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        drawer: AppDrawer(currentRoute: AppRoutes.home),
        body: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTopBar(context),
                _buildSearchBar(),
                _buildHeroBanner(context),
                _buildCategoriesSection(context),
                _buildFeaturedSection(context),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
        bottomNavigationBar: _buildBottomNav(),
      ),
    );
  }

  // ── TOP BAR ───────────────────────────────────────────────────────────
  Widget _buildTopBar(BuildContext context) {
    final user = context.watch<UserProvider>().user;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Builder(
            builder: (context) => IconButton(
              icon: Icon(
                Icons.menu_rounded,
                color: Theme.of(context).iconTheme.color,
                size: 26,
              ),
              onPressed: () {
                Scaffold.of(context).openDrawer();
              },
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ),
          const SizedBox(width: 12),
          // Left: greeting
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context).translate('welcome_back').toUpperCase(),
                style: GoogleFonts.dmSans(
                  fontWeight: FontWeight.w300,
                  fontSize: 11,
                  color: const Color(0xFF888888),
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 2),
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
                  return Text(
                    '${AppLocalizations.of(context).translate('hello')}, $name 👋',
                    style: GoogleFonts.dmSans(
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                      color: Theme.of(context).textTheme.titleLarge?.color,
                    ),
                  );
                },
              ),
            ],
          ),
          // Right: icons
          Row(
            children: [
              IconButton(
                icon: Icon(
                  Icons.notifications_outlined,
                  size: 26,
                  color: Theme.of(context).iconTheme.color,
                ),
                onPressed: () {},
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              const SizedBox(width: 12),
              // Cart with badge
              Stack(
                clipBehavior: Clip.none,
                children: [
                  IconButton(
                    icon: Icon(
                      Icons.shopping_bag_outlined,
                      size: 26,
                      color: Theme.of(context).iconTheme.color,
                    ),
                    onPressed: () => Navigator.pushNamed(context, '/cart'),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  Positioned(
                    top: -4,
                    right: -4,
                    child: Container(
                      width: 18,
                      height: 18,
                      decoration: const BoxDecoration(
                        color: Color(0xFFB5294E),
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Text(
                          '3',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── SEARCH BAR ────────────────────────────────────────────────────────
  Widget _buildSearchBar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      height: 50,
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(25),
      ),
      child: Row(
        children: [
          const SizedBox(width: 16),
          const Icon(Icons.search, color: Color(0xFF888888), size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: _searchController,
              onSubmitted: (value) {
                if (value.trim().isNotEmpty) {
                  Navigator.pushNamed(
                    context,
                    '/product-listing',
                    arguments: {'searchQuery': value.trim()},
                  );
                }
              },
              decoration: InputDecoration(
                hintText: 'Search for clothes...',
                hintStyle: GoogleFonts.dmSans(
                  fontSize: 14,
                  color: const Color(0xFFAAAAAA),
                ),
                border: InputBorder.none,
                isDense: true,
              ),
              style: GoogleFonts.dmSans(
                fontSize: 14,
                color: Theme.of(context).textTheme.bodyLarge?.color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── HERO BANNER ───────────────────────────────────────────────────────
  Widget _buildHeroBanner(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      height: 180,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: const Color(0xFF1C1C2E),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Banner image
          Image.asset(
            'assets/images/banners/banner1.png',
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) =>
                Container(color: const Color(0xFF1C1C2E)),
          ),
          // Bottom gradient overlay
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: 180 * 0.65,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [Colors.black.withValues(alpha: 0.80), Colors.transparent],
                ),
              ),
            ),
          ),
          // Text + Button overlay (bottom-left)
          Positioned(
            bottom: 16,
            left: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'SEASONAL COLLECTION',
                  style: GoogleFonts.dmSans(
                    fontWeight: FontWeight.w300,
                    fontSize: 10,
                    color: Colors.white,
                    letterSpacing: 2.0,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'New Arrivals',
                  style: GoogleFonts.cormorantGaramond(
                    fontWeight: FontWeight.bold,
                    fontSize: 28,
                    color: Colors.white,
                    height: 1.1,
                  ),
                ),
                Text(
                  '2025',
                  style: GoogleFonts.cormorantGaramond(
                    fontWeight: FontWeight.bold,
                    fontSize: 28,
                    color: Colors.white,
                    height: 1.0,
                  ),
                ),
                const SizedBox(height: 10),
                GestureDetector(
                  onTap: () => Navigator.pushNamed(context, '/product-listing', arguments: 'All'),
                  child: Container(
                    height: 36,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'Explore Now',
                      style: GoogleFonts.dmSans(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        color: const Color(0xFF1A1A1A),
                      ),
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

  // ── CATEGORIES ────────────────────────────────────────────────────────
  Widget _buildCategoriesSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header row
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppLocalizations.of(context).translate('categories'),
                style: GoogleFonts.dmSans(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                  color: Theme.of(context).textTheme.titleLarge?.color,
                ),
              ),
              GestureDetector(
                onTap: () => Navigator.pushNamed(context, '/product-listing', arguments: 'All'),
                child: Text(
                  AppLocalizations.of(context).translate('view_all'),
                  style: GoogleFonts.dmSans(
                    fontSize: 14,
                    color: const Color(0xFFB5294E),
                  ),
                ),
              ),
            ],
          ),
        ),
        // Chips row
        Padding(
          padding: const EdgeInsets.only(left: 16, top: 12),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(_categories.length, (index) {
                final bool isSelected = _selectedCategory == index;
                return GestureDetector(
                  onTap: () {
                    setState(() => _selectedCategory = index);
                  },
                  child: Container(
                    margin: EdgeInsets.only(
                      right: index < _categories.length - 1 ? 10 : 0,
                    ),
                    height: 40,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? (Theme.of(context).textTheme.bodyLarge?.color ?? const Color(0xFF1A1A1A))
                          : Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      _categories[index],
                      style: GoogleFonts.dmSans(
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                        color: isSelected
                            ? (Theme.of(context).brightness == Brightness.dark ? Colors.black : Colors.white)
                            : const Color(0xFF888888),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ],
    );
  }

  // ── FEATURED PRODUCTS (Firestore StreamBuilder) ───────────────────────
  Widget _buildFeaturedSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header row
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppLocalizations.of(context).translate('featured_products'),
                style: GoogleFonts.dmSans(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                  color: Theme.of(context).textTheme.titleLarge?.color,
                ),
              ),
              GestureDetector(
                onTap: () => Navigator.pushNamed(context, '/product-listing', arguments: 'All'),
                child: Text(
                  AppLocalizations.of(context).translate('view_all'),
                  style: GoogleFonts.dmSans(
                    fontSize: 14,
                    color: const Color(0xFFB5294E),
                  ),
                ),
              ),
            ],
          ),
        ),
        // Grid — StreamBuilder from Firestore
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: StreamBuilder<QuerySnapshot>(
            stream: _selectedCategory == 0 
                ? _firestoreService.getProductsStream()
                : _firestoreService.getProductsByCategory(_categoryRouteArgs[_selectedCategory]),
            builder: (context, snapshot) {
              // While waiting for Firestore, show local products as fallback
              if (snapshot.connectionState == ConnectionState.waiting) {
                return _buildProductGrid(AppProducts.allProducts.take(4).toList());
              }

              if (snapshot.hasError) {
                return _buildProductGrid(AppProducts.allProducts.take(4).toList());
              }

              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                // Fallback to local products if Firestore collection is empty
                return _buildProductGrid(AppProducts.allProducts.take(4).toList());
              }

              // Map Firestore documents to ProductModel
              final firestoreProducts = snapshot.data!.docs.map((doc) {
                final data = doc.data() as Map<String, dynamic>;
                data['id'] = doc.id;
                return ProductModel.fromFirestore(data);
              }).toList();

              return _buildProductGrid(firestoreProducts);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildProductGrid(List<ProductModel> products) {
    // Ensure _favorited list is big enough
    while (_favorited.length < products.length) {
      _favorited.add(false);
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: products.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.72,
      ),
      itemBuilder: (context, index) {
        final product = products[index];
        return _buildProductCard(context, index, product);
      },
    );
  }

  Widget _buildProductCard(
    BuildContext context,
    int index,
    ProductModel product,
  ) {
    final settingsProvider = context.watch<SettingsProvider>();
    return GestureDetector(
      onTap: () => Navigator.pushNamed(
        context,
        '/product-details',
        arguments: product,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image area (~60% of card)
            Expanded(
              flex: 6,
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                    ),
                    child: ProductImage(
                      imagePath: product.imagePath,
                      width: double.infinity,
                      height: 180,
                      fit: BoxFit.cover,
                    ),
                  ),
                  // Heart button top-right
                  Positioned(
                    top: 8,
                    right: 8,
                    child: GestureDetector(
                      onTap: () {
                        setState(() => _favorited[index] = !_favorited[index]);
                      },
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: Theme.of(context).scaffoldBackgroundColor,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 4,
                              offset: Offset(0, 1),
                            ),
                          ],
                        ),
                        child: Icon(
                          _favorited[index]
                              ? Icons.favorite
                              : Icons.favorite_border,
                          size: 16,
                          color: _favorited[index]
                              ? const Color(0xFFB5294E)
                              : const Color(0xFF888888),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Info area (~40% of card)
            Expanded(
              flex: 4,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      product.name,
                      style: GoogleFonts.dmSans(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: Theme.of(context).textTheme.bodyLarge?.color,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      settingsProvider.formatPrice(product.price),
                      style: GoogleFonts.dmSans(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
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
    );
  }

  // ── BOTTOM NAV ────────────────────────────────────────────────────────
  Widget _buildBottomNav() {
    final List<Map<String, dynamic>> navItems = [
      {'icon': Icons.home_outlined, 'activeIcon': Icons.home, 'label': AppLocalizations.of(context).translate('home').toUpperCase()},
      {'icon': Icons.search, 'activeIcon': Icons.search, 'label': AppLocalizations.of(context).translate('search').toUpperCase()},
      {
        'icon': Icons.shopping_bag_outlined,
        'activeIcon': Icons.shopping_bag,
        'label': AppLocalizations.of(context).translate('cart').toUpperCase(),
      },
      {
        'icon': Icons.person_outline,
        'activeIcon': Icons.person,
        'label': AppLocalizations.of(context).translate('profile').toUpperCase(),
      },
    ];

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: List.generate(navItems.length, (index) {
              final isActive = _currentNavIndex == index;
              return Expanded(
                child: GestureDetector(
                  onTap: () => _onNavTap(index),
                  behavior: HitTestBehavior.opaque,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        isActive
                            ? navItems[index]['activeIcon'] as IconData
                            : navItems[index]['icon'] as IconData,
                        size: 24,
                        color: isActive
                            ? const Color(0xFFB5294E)
                            : const Color(0xFF888888),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        navItems[index]['label'] as String,
                        style: GoogleFonts.dmSans(
                          fontSize: 10,
                          fontWeight: isActive
                              ? FontWeight.w600
                              : FontWeight.normal,
                          color: isActive
                              ? const Color(0xFFB5294E)
                              : const Color(0xFF888888),
                        ),
                      ),
                      const SizedBox(height: 2),
                      // Active dot indicator
                      Container(
                        width: isActive ? 5 : 0,
                        height: isActive ? 5 : 0,
                        decoration: const BoxDecoration(
                          color: Color(0xFFB5294E),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
