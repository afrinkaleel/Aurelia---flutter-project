import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../models/product_model.dart';
import '../../models/cart_model.dart';
import '../../widgets/common/product_image.dart';
import '../../providers/settings_provider.dart';
import '../../services/firestore_service.dart';
import 'package:provider/provider.dart';

class ProductDetailsScreen extends StatefulWidget {
  const ProductDetailsScreen({super.key});

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  int _selectedSizeIndex = 1;
  int _selectedColorIndex = 0;
  int _quantity = 1;
  bool _isWishlisted = false;
  bool _descriptionExpanded = true;

  @override
  Widget build(BuildContext context) {
    final settingsProvider = context.watch<SettingsProvider>();
    // Safely resolve argument — fall back to first product if missing
    final args = ModalRoute.of(context)?.settings.arguments;
    final ProductModel product = (args is ProductModel)
        ? args
        : const ProductModel(
            id: '0',
            name: 'Product',
            brand: 'AURELIA',
            price: 0.0,
            imagePath: '',
            description: 'No description available.',
            rating: 0,
            reviewCount: 0,
            sizes: ['S', 'M', 'L'],
            colors: [Color(0xFF1A1A1A)],
          );

    final size = MediaQuery.of(context).size;
    final double imageHeight = size.height * 0.55;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: Stack(
          children: [
            // ── MAIN SCROLLABLE CONTENT ──────────────────────────────
            SingleChildScrollView(
              child: Column(
                children: [
                  // ── TOP IMAGE AREA ──
                  SizedBox(
                    height: imageHeight,
                    width: double.infinity,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        // Product image
                        ProductImage(
                          imagePath: product.imagePath,
                          width: double.infinity,
                          height: 320,
                          fit: BoxFit.cover,
                        ),

                        // Page indicator dots — bottom center
                        Positioned(
                          bottom: 12,
                          left: 0,
                          right: 0,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // Active pill
                              Container(
                                width: 20,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              ),
                              const SizedBox(width: 6),
                              // Inactive dot
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.5),
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ── WHITE CARD CONTENT (overlaps image by 24px) ──
                  Transform.translate(
                    offset: const Offset(0, -24),
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Theme.of(context).scaffoldBackgroundColor,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(28),
                          topRight: Radius.circular(28),
                        ),
                      ),
                      padding: const EdgeInsets.fromLTRB(24, 20, 24, 120),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ── ROW 1: Brand + Price ──
                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                product.brand,
                                style: GoogleFonts.dmSans(
                                  fontWeight: FontWeight.w500,
                                  fontSize: 11,
                                  color: const Color(0xFF888888),
                                  letterSpacing: 1.5,
                                ),
                              ),
                              Text(
                                settingsProvider.formatPrice(product.price),
                                style: GoogleFonts.dmSans(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 24,
                                  color: const Color(0xFFB5294E),
                                ),
                              ),
                            ],
                          ),

                          // ── PRODUCT NAME ──
                          const SizedBox(height: 8),
                          Text(
                            product.name,
                            style: GoogleFonts.dmSans(
                              fontWeight: FontWeight.bold,
                              fontSize: 22,
                              color: Theme.of(context).textTheme.titleLarge?.color,
                            ),
                          ),

                          // ── RATING ROW ──
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              ..._buildStars(product.rating),
                              const SizedBox(width: 6),
                              Text(
                                '(${product.reviewCount} Reviews)',
                                style: GoogleFonts.dmSans(
                                  fontSize: 13,
                                  color: const Color(0xFF888888),
                                ),
                              ),
                            ],
                          ),

                          // ── DIVIDER ──
                          const SizedBox(height: 20),
                          const Divider(
                              color: Color(0xFFEEEEEE), thickness: 1),
                          const SizedBox(height: 20),

                          // ── SIZE SECTION ──
                          Text(
                            'SELECT SIZE',
                            style: GoogleFonts.dmSans(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                              color: Theme.of(context).textTheme.bodyLarge?.color,
                              letterSpacing: 1.5,
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 46,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: product.sizes.length,
                              separatorBuilder: (_, index) =>
                                  const SizedBox(width: 12),
                              itemBuilder: (context, index) {
                                final bool isSelected =
                                    _selectedSizeIndex == index;
                                return GestureDetector(
                                  onTap: () => setState(
                                      () => _selectedSizeIndex = index),
                                  child: Container(
                                    width: 46,
                                    height: 46,
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? Theme.of(context).textTheme.bodyLarge?.color ?? const Color(0xFF1A1A1A)
                                          : Colors.transparent,
                                      shape: BoxShape.circle,
                                      border: isSelected
                                          ? null
                                          : Border.all(
                                              color:
                                                  const Color(0xFFEEEEEE),
                                              width: 1,
                                            ),
                                    ),
                                    child: Center(
                                      child: Text(
                                        product.sizes[index],
                                        style: GoogleFonts.dmSans(
                                          fontWeight: FontWeight.w500,
                                          fontSize: 14,
                                          color: isSelected
                                              ? Colors.white
                                              : const Color(0xFF888888),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),

                          // ── COLOR SECTION ──
                          const SizedBox(height: 20),
                          Text(
                            'COLOR',
                            style: GoogleFonts.dmSans(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                              color: Theme.of(context).textTheme.bodyLarge?.color,
                              letterSpacing: 1.5,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: List.generate(
                                product.colors.length, (index) {
                              final bool isSelected =
                                  _selectedColorIndex == index;
                              return GestureDetector(
                                onTap: () => setState(
                                    () => _selectedColorIndex = index),
                                child: Container(
                                  margin: EdgeInsets.only(
                                      right: index <
                                              product.colors.length - 1
                                          ? 16
                                          : 0),
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: isSelected
                                        ? Border.all(
                                            color: Theme.of(context).textTheme.bodyLarge?.color ?? const Color(0xFF1A1A1A),
                                            width: 2,
                                          )
                                        : null,
                                  ),
                                  padding: isSelected
                                      ? const EdgeInsets.all(3)
                                      : null,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: product.colors[index],
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),

                          // ── DESCRIPTION ──
                          const SizedBox(height: 20),
                          Container(
                            decoration: const BoxDecoration(
                              border: Border.symmetric(
                                horizontal: BorderSide(
                                    color: Color(0xFFEEEEEE), width: 1),
                              ),
                            ),
                            child: Column(
                              children: [
                                GestureDetector(
                                  onTap: () => setState(() =>
                                      _descriptionExpanded =
                                          !_descriptionExpanded),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 16),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Description',
                                          style: GoogleFonts.dmSans(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 16,
                                            color: Theme.of(context).textTheme.bodyLarge?.color,
                                          ),
                                        ),
                                        Icon(
                                          _descriptionExpanded
                                              ? Icons.keyboard_arrow_up
                                              : Icons.keyboard_arrow_down,
                                          color:
                                              const Color(0xFF888888),
                                          size: 20,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                if (_descriptionExpanded)
                                  Padding(
                                    padding: const EdgeInsets.only(
                                        bottom: 16),
                                    child: Text(
                                      product.description,
                                      style: GoogleFonts.dmSans(
                                        fontSize: 14,
                                        color: const Color(0xFF888888),
                                        height: 1.6,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),

                          // ── QUANTITY ──
                          const SizedBox(height: 20),
                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Quantity',
                                style: GoogleFonts.dmSans(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                  color: const Color(0xFF1A1A1A),
                                ),
                              ),
                              Row(
                                children: [
                                  // Minus button
                                  GestureDetector(
                                    onTap: () {
                                      if (_quantity > 1) {
                                        setState(() => _quantity--);
                                      }
                                    },
                                    child: Container(
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: const Color(0xFFEEEEEE),
                                          width: 1,
                                        ),
                                      ),
                                       child: Icon(Icons.remove,
                                          size: 16,
                                          color: Theme.of(context).iconTheme.color),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16),
                                    child: Text(
                                      '$_quantity',
                                       style: GoogleFonts.dmSans(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                        color: Theme.of(context).textTheme.bodyLarge?.color,
                                      ),
                                    ),
                                  ),
                                  // Plus button
                                  GestureDetector(
                                    onTap: () =>
                                        setState(() => _quantity++),
                                    child: Container(
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: const Color(0xFFEEEEEE),
                                          width: 1,
                                        ),
                                      ),
                                       child: Icon(Icons.add,
                                          size: 16,
                                          color: Theme.of(context).iconTheme.color),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── OVERLAY BACK BUTTON ──────────────────────────────────
            Positioned(
              top: 50,
              left: 16,
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.92),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.10),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.arrow_back_ios_new,
                    size: 18,
                    color: Color(0xFF1A1A1A),
                  ),
                ),
              ),
            ),

            // ── OVERLAY WISHLIST BUTTON ──────────────────────────────
            Positioned(
              top: 50,
              right: 16,
              child: GestureDetector(
                onTap: () =>
                    setState(() => _isWishlisted = !_isWishlisted),
                child: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.92),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.10),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(
                    _isWishlisted
                        ? Icons.favorite
                        : Icons.favorite_border,
                    size: 20,
                    color: _isWishlisted
                        ? const Color(0xFFB5294E)
                        : Theme.of(context).iconTheme.color,
                  ),
                ),
              ),
            ),

            // ── STICKY ADD TO CART BUTTON ────────────────────────────
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                color: Theme.of(context).scaffoldBackgroundColor,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: () async {
                      final user = FirebaseAuth.instance.currentUser;
                      if (user == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Please log in to add items to cart')),
                        );
                        return;
                      }

                      try {
                        await _firestoreService.addToCart(user.uid, {
                          'productId': product.id,
                          'name': product.name,
                          'brand': product.brand,
                          'price': product.price,
                          'image': product.imagePath,
                          'size': _selectedSizeIndex >= 0 && product.sizes != null
                              ? product.sizes![_selectedSizeIndex]
                              : '',
                          'color': _selectedColorIndex >= 0 && product.colors != null
                              ? _getColorName(product.colors![_selectedColorIndex])
                              : '',
                        });
                        
                        if (!context.mounted) return;

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              '${product.name} added to cart!',
                              style: GoogleFonts.dmSans(
                                  color: Colors.white, fontSize: 14),
                            ),
                            backgroundColor: const Color(0xFFB5294E),
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                        
                        Future.delayed(const Duration(seconds: 2), () {
                          if (context.mounted) {
                            Navigator.pushNamed(context, '/cart');
                          }
                        });
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Failed to add to cart: $e')),
                          );
                        }
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFB5294E),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      elevation: 0,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.shopping_bag_outlined,
                          color: Colors.white,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Add to Cart',
                          style: GoogleFonts.dmSans(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getColorName(Color color) {
    final Map<int, String> colorNames = {
      0xFFF5E6D0: 'Cream',
      0xFF1A1A1A: 'Black',
      0xFFD0D0D0: 'Light Grey',
      0xFFD4B896: 'Tan',
      0xFFB5294E: 'Berry',
      0xFFC8B4E8: 'Lavender',
      0xFF888888: 'Grey',
      0xFF8B6914: 'Bronze',
      0xFF3D5A80: 'Navy',
      0xFFB0C4DE: 'Light Blue',
      0xFFD2B48C: 'Khaki',
      0xFF1C3A5E: 'Deep Navy',
      0xFF7EC8C8: 'Teal',
      0xFF6B8C42: 'Olive',
    };
    return colorNames[color.value] ?? 'Standard';
  }

  // ── STAR BUILDER ──────────────────────────────────────────────────────
  List<Widget> _buildStars(double rating) {
    final List<Widget> stars = [];
    for (int i = 1; i <= 5; i++) {
      if (i <= rating.floor()) {
        stars.add(const Icon(Icons.star, color: Color(0xFFF5A623), size: 18));
      } else if (i - rating < 1 && rating % 1 >= 0.5) {
        stars.add(
            const Icon(Icons.star_half, color: Color(0xFFF5A623), size: 18));
      } else {
        stars.add(const Icon(Icons.star_border,
            color: Color(0xFFF5A623), size: 18));
      }
    }
    return stars;
  }
}
