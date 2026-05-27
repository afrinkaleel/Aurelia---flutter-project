import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_products.dart';
import '../../widgets/common/product_image.dart';
import '../../models/product_model.dart';
import '../../providers/settings_provider.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/firestore_service.dart';

class ProductListingScreen extends StatefulWidget {
  const ProductListingScreen({super.key});

  @override
  State<ProductListingScreen> createState() => _ProductListingScreenState();
}

class _ProductListingScreenState extends State<ProductListingScreen> {
  int _selectedFilter = 0;
  int _currentNavIndex = 1; // Search/Explore is active
  final Set<String> _favoritedIds = {};
  final List<String> _filters = ['All', 'Price ↑', 'Price ↓', 'New In'];
  final FirestoreService _firestoreService = FirestoreService();

  String _buildTitle(String category) {
    if (category == 'Kids') return "Kids' Collection";
    return "$category's Collection";
  }

  void _onNavTap(BuildContext context, int index) {
    if (index == _currentNavIndex) return;
    setState(() => _currentNavIndex = index);
    switch (index) {
      case 0:
        Navigator.pushReplacementNamed(context, '/home');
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
    final arguments = ModalRoute.of(context)?.settings.arguments;
    String category = 'All';
    String? searchQuery;

    if (arguments is String) {
      category = arguments;
    } else if (arguments is Map<String, dynamic>) {
      category = arguments['category'] ?? 'All';
      searchQuery = arguments['searchQuery'];
    }

    final String title = searchQuery != null ? 'Search Results' : _buildTitle(category);

    // No need to clear/generate favorited list as it's now ID-based

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            icon: Icon(
              Icons.arrow_back_ios,
              color: Theme.of(context).iconTheme.color,
              size: 20,
            ),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            title,
            style: GoogleFonts.dmSans(
              fontWeight: FontWeight.bold,
              fontSize: 20,
              color: Theme.of(context).textTheme.titleLarge?.color,
            ),
          ),
          centerTitle: true,
          actions: [
            IconButton(
              icon: Icon(Icons.tune, color: Theme.of(context).iconTheme.color, size: 24),
              onPressed: () {},
            ),
          ],
        ),
        body: Column(
          children: [
            // ── FILTER CHIPS ROW ─────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: List.generate(_filters.length, (index) {
                    final bool isSelected = _selectedFilter == index;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedFilter = index),
                      child: Container(
                        margin: EdgeInsets.only(
                          right: index < _filters.length - 1 ? 10 : 0,
                        ),
                        height: 38,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFF1A1A1A)
                              : const Color(0xFFF5F5F5),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          _filters[index],
                          style: GoogleFonts.dmSans(
                            fontSize: 13,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.normal,
                            color: isSelected
                                ? Colors.white
                                : const Color(0xFF888888),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),

            // ── PRODUCT GRID ─────────────────────────────────────────
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: category == 'All' 
                    ? _firestoreService.getProductsStream()
                    : _firestoreService.getProductsByCategory(category),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator(color: Color(0xFFB5294E)));
                  }

                  if (snapshot.hasError) {
                    return Center(child: Text('Something went wrong', style: GoogleFonts.dmSans(color: Colors.grey)));
                  }

                  final docs = snapshot.data?.docs ?? [];
                  List<ProductModel> products = docs.map((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    data['id'] = doc.id;
                    return ProductModel.fromFirestore(data);
                  }).toList();

                  if (searchQuery != null && searchQuery.isNotEmpty) {
                    final String query = searchQuery.toLowerCase();
                    products = products
                        .where((p) =>
                            p.name.toLowerCase().contains(query) ||
                            p.brand.toLowerCase().contains(query))
                        .toList();
                  }

                  if (_selectedFilter == 1) {
                    products.sort((a, b) => a.price.compareTo(b.price));
                  } else if (_selectedFilter == 2) {
                    products.sort((a, b) => b.price.compareTo(a.price));
                  } else if (_selectedFilter == 3) {
                    products.sort((a, b) {
                      int idA = int.tryParse(a.id.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
                      int idB = int.tryParse(b.id.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
                      return idB.compareTo(idA);
                    });
                  }

                  if (products.isEmpty) {
                    return Center(
                      child: Text(
                        'No products found.',
                        style: GoogleFonts.dmSans(color: Colors.grey),
                      ),
                    );
                  }

                  return GridView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: products.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.68,
                    ),
                    itemBuilder: (context, index) {
                      return _buildProductCard(context, index, products);
                    },
                  );
                },
              ),
            ),
          ],
        ),
        bottomNavigationBar: _buildBottomNav(context),
      ),
    );
  }

  // ── PRODUCT CARD ──────────────────────────────────────────────────────
  Widget _buildProductCard(
    BuildContext context,
    int index,
    List<ProductModel> products,
  ) {
    final product = products[index];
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
            // Image area — 62% of card
            Expanded(
              flex: 62,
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
                  // Heart button
                  Positioned(
                    top: 8,
                    right: 8,
                    child: GestureDetector(
                      onTap: () => setState(() {
                        if (_favoritedIds.contains(product.id)) {
                          _favoritedIds.remove(product.id);
                        } else {
                          _favoritedIds.add(product.id);
                        }
                      }),
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.10),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Icon(
                          _favoritedIds.contains(product.id)
                              ? Icons.favorite
                              : Icons.favorite_border,
                          size: 18,
                          color: _favoritedIds.contains(product.id)
                              ? const Color(0xFFB5294E)
                              : const Color(0xFF888888),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Info area — 38% of card
            Expanded(
              flex: 38,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      product.brand,
                      style: GoogleFonts.dmSans(
                        fontWeight: FontWeight.w500,
                        fontSize: 10,
                        color: const Color(0xFF888888),
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 3),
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
  Widget _buildBottomNav(BuildContext context) {
    final List<Map<String, dynamic>> navItems = [
      {'icon': Icons.home_outlined, 'activeIcon': Icons.home, 'label': 'HOME'},
      {'icon': Icons.search, 'activeIcon': Icons.search, 'label': 'EXPLORE'},
      {
        'icon': Icons.shopping_cart_outlined,
        'activeIcon': Icons.shopping_cart,
        'label': 'CART',
      },
      {
        'icon': Icons.person_outline,
        'activeIcon': Icons.person,
        'label': 'PROFILE',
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
              final bool isActive = _currentNavIndex == index;
              return Expanded(
                child: GestureDetector(
                  onTap: () => _onNavTap(context, index),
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
