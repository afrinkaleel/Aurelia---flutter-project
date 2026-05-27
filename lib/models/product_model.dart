import 'package:flutter/material.dart';

class ProductModel {
  final String id;
  final String name;
  final String brand;
  final double price;
  final String imagePath;
  final String imageUrl;
  final String description;
  final double rating;
  final int reviewCount;
  final List<String> sizes;
  final List<Color> colors;

  const ProductModel({
    required this.id,
    required this.name,
    required this.brand,
    required this.price,
    required this.imagePath,
    this.imageUrl = '',
    required this.description,
    required this.rating,
    required this.reviewCount,
    required this.sizes,
    required this.colors,
  });

  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'name': name,
      'brand': brand,
      'price': price,
      'imagePath': imagePath,
      'imageUrl': imageUrl,
      'description': description,
      'rating': rating,
      'reviewCount': reviewCount,
      'sizes': sizes,
      'colors': colors.map((c) => c.value).toList(),
    };
  }

  factory ProductModel.fromFirestore(Map<String, dynamic> data) {
    final rawImagePath = data['imagePath']?.toString() ?? '';
    final safeImagePath = rawImagePath.isEmpty ? 'assets/images/products/product 1.png' : rawImagePath;
    
    return ProductModel(
      id: data['id'] ?? '',
      name: data['name'] ?? '',
      brand: data['brand'] ?? '',
      price: (data['price'] as num?)?.toDouble() ?? 0.0,
      imagePath: safeImagePath,
      imageUrl: data['imageUrl'] ?? rawImagePath,
      description: data['description'] ?? '',
      rating: (data['rating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: data['reviewCount'] ?? 0,
      sizes: List<String>.from(data['sizes'] ?? []),
      colors: (data['colors'] as List?)?.map((c) => Color(c)).toList() ?? [],
    );
  }
}
