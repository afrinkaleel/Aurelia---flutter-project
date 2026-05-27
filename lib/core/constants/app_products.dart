import 'package:flutter/material.dart';
import '../../models/product_model.dart';

class AppProducts {
  static List<ProductModel> get allProducts => [
        ...womenProducts,
        ...menProducts,
        ...kidsProducts,
      ];

  // ─────────────────────────────────────
  // WOMEN'S COLLECTION PRODUCTS
  // ─────────────────────────────────────
  static const List<ProductModel> womenProducts = [
    ProductModel(
      id: 'w1',
      name: 'Structured Linen Blazer',
      brand: 'AURELIA ESSENTIALS',
      price: 189.0,
      imagePath: 'assets/images/products/women_product1.png',
      description: 'Lightweight linen blazer perfect for warmer seasons. '
          'Relaxed structured fit with subtle texture that adds depth to minimalist looks. '
          'Breathable and effortlessly elegant.',
      rating: 4.6,
      reviewCount: 89,
      sizes: ['XS', 'S', 'M', 'L', 'XL'],
      colors: [
        Color(0xFFF5E6D0),
        Color(0xFF1A1A1A),
        Color(0xFFD0D0D0),
      ],
    ),
    ProductModel(
      id: 'w2',
      name: 'Silk Slip Dress',
      brand: 'NIGHTFALL SERIES',
      price: 245.0,
      imagePath: 'assets/images/products/women_product2.png',
      description: 'Fluid silk slip dress with a bias-cut silhouette that drapes beautifully. '
          'Features delicate spaghetti straps and a subtle cowl neckline for understated evening glamour.',
      rating: 4.9,
      reviewCount: 143,
      sizes: ['XS', 'S', 'M', 'L'],
      colors: [
        Color(0xFFD4B896),
        Color(0xFF1A1A1A),
        Color(0xFFB5294E),
        Color(0xFFC8B4E8),
      ],
    ),
    ProductModel(
      id: 'w3',
      name: 'Cashmere Ribbed Knit',
      brand: 'WINTER CAPSULE',
      price: 310.0,
      imagePath: 'assets/images/products/women_product3.png',
      description: 'Fine ribbed cashmere sweater with a relaxed turtleneck. '
          'Crafted from Grade A cashmere for exceptional softness. '
          'A timeless investment piece for any wardrobe.',
      rating: 4.7,
      reviewCount: 67,
      sizes: ['S', 'M', 'L', 'XL'],
      colors: [
        Color(0xFF888888),
        Color(0xFFD0D0D0),
        Color(0xFF1A1A1A),
      ],
    ),
    ProductModel(
      id: 'w4',
      name: 'Minimalist Tote Bag',
      brand: 'LEATHER GOODS',
      price: 450.0,
      imagePath: 'assets/images/products/women_product4.png',
      description: 'Hand-stitched full-grain leather tote with a structured silhouette. '
          'Spacious interior with suede lining and gold-tone hardware. '
          'A true Aurelia signature piece.',
      rating: 4.8,
      reviewCount: 112,
      sizes: ['OS'],
      colors: [
        Color(0xFF8B6914),
        Color(0xFF1A1A1A),
        Color(0xFFD0D0D0),
      ],
    ),
    ProductModel(
      id: 'w5',
      name: 'Oversized Wool Coat',
      brand: 'OUTERWEAR',
      price: 580.0,
      imagePath: 'assets/images/products/women_product5.png',
      description: 'Dramatic oversized wool coat with a dropped shoulder silhouette. '
          'Double-faced wool blend for maximum warmth. Clean lapels and hidden button closure for a sleek finish.',
      rating: 4.9,
      reviewCount: 201,
      sizes: ['XS', 'S', 'M', 'L', 'XL'],
      colors: [
        Color(0xFF888888),
        Color(0xFF1A1A1A),
        Color(0xFFF5E6D0),
      ],
    ),
    ProductModel(
      id: 'w6',
      name: 'Tailored Wide-Leg Pant',
      brand: 'AURELIA ESSENTIALS',
      price: 155.0,
      imagePath: 'assets/images/products/women_product6.png',
      description: 'High-waisted wide-leg trousers in a fluid crepe fabric. '
          'Elegantly tailored with a long silhouette that elongates the frame. '
          'Perfect for elevated casual and formal occasions.',
      rating: 4.4,
      reviewCount: 58,
      sizes: ['XS', 'S', 'M', 'L', 'XL'],
      colors: [
        Color(0xFF1A1A1A),
        Color(0xFF3D5A80),
        Color(0xFFD0D0D0),
      ],
    ),
  ];

  // ─────────────────────────────────────
  // MEN'S COLLECTION PRODUCTS
  // ─────────────────────────────────────
  static const List<ProductModel> menProducts = [
    ProductModel(
      id: 'm1',
      name: 'Slim Fit Oxford Shirt',
      brand: 'MODERN TAILORING',
      price: 120.0,
      imagePath: 'assets/images/products/men_product1.png',
      description: 'Classic slim fit Oxford shirt in a premium cotton blend. '
          'Features a button-down collar and subtle texture that works perfectly from desk to dinner.',
      rating: 4.5,
      reviewCount: 88,
      sizes: ['S', 'M', 'L', 'XL', 'XXL'],
      colors: [
        Color(0xFFB0C4DE),
        Color(0xFF1A1A1A),
        Color(0xFFD0D0D0),
      ],
    ),
    ProductModel(
      id: 'm2',
      name: 'Chino Trousers',
      brand: 'URBAN SERIES',
      price: 165.0,
      imagePath: 'assets/images/products/men_product2.png',
      description: 'Refined chino trousers with a tapered fit and clean finish. '
          'Made from stretch cotton twill for all-day comfort. The perfect smart-casual essential.',
      rating: 4.4,
      reviewCount: 64,
      sizes: ['S', 'M', 'L', 'XL'],
      colors: [
        Color(0xFFD2B48C),
        Color(0xFF1A1A1A),
        Color(0xFF3D5A80),
      ],
    ),
    ProductModel(
      id: 'm3',
      name: 'Merino Wool Sweater',
      brand: 'WINTER CAPSULE',
      price: 235.0,
      imagePath: 'assets/images/products/men_product3.png',
      description: 'Luxuriously soft merino wool sweater with ribbed cuffs and hem. '
          'Lightweight yet incredibly warm — ideal for layering or wearing as a standalone piece.',
      rating: 4.7,
      reviewCount: 91,
      sizes: ['S', 'M', 'L', 'XL', 'XXL'],
      colors: [
        Color(0xFF888888),
        Color(0xFF1A1A1A),
        Color(0xFFD2B48C),
      ],
    ),
    ProductModel(
      id: 'm4',
      name: 'Structured Navy Blazer',
      brand: 'MODERN TAILORING',
      price: 299.0,
      imagePath: 'assets/images/products/men_product4.png',
      description: 'A sharp navy blazer tailored for the modern gentleman. '
          'Single-breasted with notch lapels and a clean back vent. Pairs effortlessly with chinos or trousers.',
      rating: 4.8,
      reviewCount: 117,
      sizes: ['S', 'M', 'L', 'XL'],
      colors: [
        Color(0xFF1C3A5E),
        Color(0xFF1A1A1A),
        Color(0xFF888888),
      ],
    ),
    ProductModel(
      id: 'm5',
      name: 'Leather Belt',
      brand: 'LEATHER GOODS',
      price: 89.0,
      imagePath: 'assets/images/products/men_product5.png',
      description: 'Full-grain leather belt with a polished silver buckle. '
          'Cut from a single piece of hide for maximum durability. A wardrobe essential that only improves with age.',
      rating: 4.6,
      reviewCount: 73,
      sizes: ['S', 'M', 'L', 'XL'],
      colors: [
        Color(0xFF1A1A1A),
        Color(0xFF8B6914),
        Color(0xFFD2B48C),
      ],
    ),
    ProductModel(
      id: 'm6',
      name: 'Tailored Wool Trouser',
      brand: 'URBAN SERIES',
      price: 195.0,
      imagePath: 'assets/images/products/men_product6.png',
      description: 'Slim tapered wool trousers with a flat front and side pockets. '
          'Dry-clean only premium fabric that holds its shape perfectly all day.',
      rating: 4.5,
      reviewCount: 49,
      sizes: ['S', 'M', 'L', 'XL', 'XXL'],
      colors: [
        Color(0xFF888888),
        Color(0xFF1A1A1A),
        Color(0xFF3D5A80),
      ],
    ),
  ];

  // ─────────────────────────────────────
  // KIDS' COLLECTION PRODUCTS
  // ─────────────────────────────────────
  static const List<ProductModel> kidsProducts = [
    ProductModel(
      id: 'k1',
      name: 'Denim Dungarees',
      brand: 'JUNIOR ESSENTIALS',
      price: 75.0,
      imagePath: 'assets/images/products/kids_product1.png',
      description: 'Adorable denim dungarees for little ones. Made from soft stretch denim for easy movement. '
          'Adjustable shoulder straps and front bib pocket.',
      rating: 4.7,
      reviewCount: 56,
      sizes: ['2Y', '4Y', '6Y', '8Y', '10Y'],
      colors: [
        Color(0xFF3D5A80),
        Color(0xFF1A1A1A),
      ],
    ),
    ProductModel(
      id: 'k2',
      name: 'Striped Cotton Tee',
      brand: 'JUNIOR ESSENTIALS',
      price: 45.0,
      imagePath: 'assets/images/products/kids_product2.png',
      description: 'Classic striped cotton tee in a relaxed fit. 100% organic cotton that is gentle on sensitive skin. '
          'Easy to wash and keeps its shape wash after wash.',
      rating: 4.5,
      reviewCount: 42,
      sizes: ['2Y', '4Y', '6Y', '8Y'],
      colors: [
        Color(0xFFD2B48C),
        Color(0xFF1A1A1A),
        Color(0xFFB5294E),
      ],
    ),
    ProductModel(
      id: 'k3',
      name: 'Knit Cardigan',
      brand: 'WINTER JUNIOR',
      price: 95.0,
      imagePath: 'assets/images/products/kids_product3.png',
      description: 'Soft knit cardigan with button front and ribbed cuffs. Perfect layering piece for cooler days. '
          'Machine washable and comes in fun seasonal colors.',
      rating: 4.6,
      reviewCount: 38,
      sizes: ['2Y', '4Y', '6Y', '8Y', '10Y'],
      colors: [
        Color(0xFF7EC8C8),
        Color(0xFFD0D0D0),
        Color(0xFFB5294E),
      ],
    ),
    ProductModel(
      id: 'k4',
      name: 'Cargo Shorts',
      brand: 'JUNIOR ESSENTIALS',
      price: 55.0,
      imagePath: 'assets/images/products/kids_product4.png',
      description: 'Practical cargo shorts with multiple pockets for little adventurers. '
          'Durable cotton blend with elastic waistband for all-day comfort.',
      rating: 4.4,
      reviewCount: 29,
      sizes: ['4Y', '6Y', '8Y', '10Y', '12Y'],
      colors: [
        Color(0xFF6B8C42),
        Color(0xFF1A1A1A),
        Color(0xFFD2B48C),
      ],
    ),
    ProductModel(
      id: 'k5',
      name: 'Canvas Sneakers',
      brand: 'JUNIOR FOOTWEAR',
      price: 65.0,
      imagePath: 'assets/images/products/kids_product5.png',
      description: 'Classic canvas sneakers with rubber sole. Lightweight and breathable for active kids. '
          'Easy slip-on design with elastic laces for independence.',
      rating: 4.8,
      reviewCount: 67,
      sizes: ['EU 28', 'EU 30', 'EU 32', 'EU 34'],
      colors: [
        Color(0xFF1A1A1A),
        Color(0xFFD0D0D0),
        Color(0xFF3D5A80),
      ],
    ),
    ProductModel(
      id: 'k6',
      name: 'Floral Summer Dress',
      brand: 'JUNIOR COLLECTION',
      price: 70.0,
      imagePath: 'assets/images/products/kids_product6.png',
      description: 'Pretty floral print dress in lightweight cotton. Features a smocked bodice and flutter sleeves. '
          'Perfect for warm days and special occasions alike.',
      rating: 4.7,
      reviewCount: 44,
      sizes: ['2Y', '4Y', '6Y', '8Y'],
      colors: [
        Color(0xFFB5294E),
        Color(0xFFF5E6D0),
        Color(0xFF7EC8C8),
      ],
    ),
  ];

  // ─────────────────────────────────────
  // HELPER: Get list by category name
  // ─────────────────────────────────────
  static List<ProductModel> getByCategory(String category) {
    switch (category.toLowerCase()) {
      case 'women':
        return womenProducts;
      case 'men':
        return menProducts;
      case 'kids':
        return kidsProducts;
      default:
        return allProducts;
    }
  }

  /// Get product by id, falls back to first product if not found.
  static ProductModel getById(String id) {
    return allProducts.firstWhere(
      (p) => p.id == id,
      orElse: () => allProducts[0],
    );
  }
}
