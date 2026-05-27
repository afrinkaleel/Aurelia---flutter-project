import 'package:cloud_firestore/cloud_firestore.dart';

class CartItem {
  final String cartDocId; // The actual Firestore document ID
  final String productId;
  final String productName;
  final String brand;
  final double price;
  final String imagePath;
  final String imageUrl;
  final int quantity;
  final String? size;
  final String? color;

  const CartItem({
    this.cartDocId = '', // Default empty for new items before they get an ID
    required this.productId,
    required this.productName,
    required this.brand,
    required this.price,
    required this.imagePath,
    this.imageUrl = '',
    required this.quantity,
    this.size,
    this.color,
  });

  /// Convert to a plain Map for Firestore — only String, int, double values.
  Map<String, dynamic> toFirestore() {
    return {
      'productId': productId,
      'productName': productName,
      'brand': brand,
      'price': price,
      'imagePath': imagePath,
      'imageUrl': imageUrl,
      'quantity': quantity,
      if (size != null) 'size': size,
      if (color != null) 'color': color,
    };
  }

  /// Create a CartItem from a Firestore DocumentSnapshot.
  factory CartItem.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final rawImagePath = (data['imagePath'] ?? data['image'])?.toString() ?? '';
    final safeImagePath = rawImagePath.isEmpty ? 'assets/images/products/product 1.png' : rawImagePath;
    
    return CartItem(
      cartDocId: doc.id,
      productId: data['productId'] ?? doc.id,
      productName: data['productName'] ?? data['name'] ?? '',
      brand: data['brand'] ?? '',
      price: (data['price'] ?? 0).toDouble(),
      imagePath: safeImagePath,
      imageUrl: data['imageUrl'] ?? rawImagePath,
      quantity: (data['quantity'] ?? 1).toInt(),
      size: data['size'] as String?,
      color: data['color'] as String?,
    );
  }

  /// Return a copy with updated quantity.
  CartItem copyWith({int? quantity}) {
    return CartItem(
      cartDocId: cartDocId,
      productId: productId,
      productName: productName,
      brand: brand,
      price: price,
      imagePath: imagePath,
      imageUrl: imageUrl,
      quantity: quantity ?? this.quantity,
      size: size,
      color: color,
    );
  }
}
