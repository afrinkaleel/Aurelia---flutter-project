import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/cart_model.dart';
import '../models/order_model.dart';
import '../models/user_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ── PRODUCTS ────────────────────────────────────────────────────────────

  /// Stream all products from the 'products' collection.
  Stream<QuerySnapshot> getProductsStream() {
    return _db.collection('products').snapshots();
  }

  /// Stream products filtered by category.
  Stream<QuerySnapshot> getProductsByCategory(String category) {
    return _db
        .collection('products')
        .where('category', isEqualTo: category)
        .snapshots();
  }

  // ── CART ─────────────────────────────────────────────────────────────────

  Stream<List<Map<String, dynamic>>> getCartItems(String uid) {
    return _db
        .collection('users')
        .doc(uid)
        .collection('cart')
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) {
              final data = doc.data();
              data['docId'] = doc.id; // include doc ID for delete
              return data;
            }).toList());
  }

  Future<void> addToCart(String uid, Map<String, dynamic> cartItem) async {
    final cartRef = _db
        .collection('users')
        .doc(uid)
        .collection('cart');

    // Check if same product+size+color combo already exists
    final existing = await cartRef
        .where('productId', isEqualTo: cartItem['productId'])
        .where('size', isEqualTo: cartItem['size'])
        .where('color', isEqualTo: cartItem['color'])
        .get();

    if (existing.docs.isNotEmpty) {
      // Already in cart → increment quantity
      await cartRef.doc(existing.docs.first.id).update({
        'quantity': FieldValue.increment(1),
      });
      print('CART: incremented quantity for ${cartItem['productId']}');
    } else {
      // New item → add to cart
      await cartRef.add({
        'productId': cartItem['productId'],
        'name': cartItem['name'],
        'brand': cartItem['brand'] ?? '',
        'price': cartItem['price'],
        'image': cartItem['image'] ?? '',
        'size': cartItem['size'] ?? '',
        'color': cartItem['color'] ?? '',
        'quantity': 1,
        'addedAt': FieldValue.serverTimestamp(),
      });
      print('CART: added ${cartItem['productId']} for user $uid');
    }
  }

  Future<void> removeFromCart(String uid, String docId) async {
    await _db
        .collection('users')
        .doc(uid)
        .collection('cart')
        .doc(docId)
        .delete();
    print('CART: removed $docId for user $uid');
  }

  Future<void> updateCartQuantity(
      String uid, String docId, int newQty) async {
    if (newQty <= 0) {
      await removeFromCart(uid, docId);
    } else {
      await _db
          .collection('users')
          .doc(uid)
          .collection('cart')
          .doc(docId)
          .update({'quantity': newQty});
    }
  }

  // ── ORDERS ──────────────────────────────────────────────────────────────

  /// Get all orders for a user
  Stream<List<Map<String, dynamic>>> getUserOrders(String uid) {
    return _db
        .collection('orders')
        .where('userId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) {
              final data = doc.data();
              data['orderId'] = doc.id;
              return data;
            }).toList());
  }

  /// Place order and clear cart atomically
  Future<String> placeOrder({
    required String userId,
    required List<Map<String, dynamic>> cartItems,
    required double totalAmount,
    required String deliveryName,
    required String deliveryAddress,
    required String deliveryPhone,
    required String paymentMethod,
  }) async {
    final batch = _db.batch();

    // Step 1: Create order document in "orders" collection
    final orderRef = _db.collection('orders').doc();
    final itemsMap = cartItems.map((item) => {
      'productId': item['productId'],
      'productName': item['name'] ?? '',
      'brand': item['brand'] ?? '',
      'imagePath': item['image'] ?? '',
      'price': item['price'] ?? 0.0,
      'quantity': item['quantity'] ?? 1,
      'color': item['color'] ?? '',
      'size': item['size'] ?? '',
    }).toList();
    
    final order = OrderModel(
      orderId: orderRef.id,
      userId: userId,
      items: itemsMap,
      totalAmount: totalAmount,
      deliveryName: deliveryName,
      deliveryAddress: deliveryAddress,
      deliveryPhone: deliveryPhone,
      paymentMethod: paymentMethod,
      status: 'pending',
      createdAt: DateTime.now(),
    );
    
    batch.set(orderRef, order.toFirestore());

    // Step 2: Clear all cart items from users/{uid}/cart
    for (final item in cartItems) {
      final cartItemRef = _db
          .collection('users')
          .doc(userId)
          .collection('cart')
          .doc(item['docId']);
      batch.delete(cartItemRef);
    }

    await batch.commit();
    return orderRef.id;
  }

  // ── USER PROFILE ────────────────────────────────────────────────────────

  Future<void> createUserProfile(UserModel user) async {
    await _db
        .collection('users')
        .doc(user.uid)
        .set(user.toFirestore(), SetOptions(merge: true));
  }

  Future<UserModel?> getUserProfile(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (doc.exists) return UserModel.fromFirestore(doc);
    return null;
  }

  Stream<UserModel?> getUserProfileStream(String uid) {
    return _db
        .collection('users')
        .doc(uid)
        .snapshots()
        .map((doc) => doc.exists ? UserModel.fromFirestore(doc) : null);
  }

  Future<void> updateUserProfile(String uid, Map<String, dynamic> data) async {
    await _db.collection('users').doc(uid).set(data, SetOptions(merge: true));
  }

  // ── TEMPORARY SCRIPT ────────────────────────────────────────────────────

  Future<void> updateProductImageUrls() async {
    final Map<String, String> cloudinaryUrls = {
      'k1': 'https://res.cloudinary.com/dkebk2tuw/image/upload/v1779742910/kids_product1_ty15d8.png',
      'k2': 'https://res.cloudinary.com/dkebk2tuw/image/upload/v1779775849/kids_product2_cbgri0.png',
      'k3': 'https://res.cloudinary.com/dkebk2tuw/image/upload/v1779775854/kids_product3_lagxpd.png',
      'k4': 'https://res.cloudinary.com/dkebk2tuw/image/upload/v1779775881/kids_product4_p1qwg5.png',
      'k5': 'https://res.cloudinary.com/dkebk2tuw/image/upload/v1779775886/kids_product5_eyle4z.png',
      'k6': 'https://res.cloudinary.com/dkebk2tuw/image/upload/v1779775889/kids_product6_azsklc.png',
      'm1': 'https://res.cloudinary.com/dkebk2tuw/image/upload/v1779775895/men_product1_sysil5.png',
      'm2': 'https://res.cloudinary.com/dkebk2tuw/image/upload/v1779775905/men_product2_hl5gzm.png',
      'm3': 'https://res.cloudinary.com/dkebk2tuw/image/upload/v1779775907/men_product3_deqnxe.png',
      'm4': 'https://res.cloudinary.com/dkebk2tuw/image/upload/v1779775909/men_product4_rcgnlx.png',
      'm5': 'https://res.cloudinary.com/dkebk2tuw/image/upload/v1779775920/men_product5_zsdh3c.png',
      'm6': 'https://res.cloudinary.com/dkebk2tuw/image/upload/v1779775923/men_product6_sscq2b.png',
      'w1': 'https://res.cloudinary.com/dkebk2tuw/image/upload/v1779775947/women_product1_diqqka.png',
      'w2': 'https://res.cloudinary.com/dkebk2tuw/image/upload/v1779775953/women_product2_uoesjo.png',
      'w3': 'https://res.cloudinary.com/dkebk2tuw/image/upload/v1779775959/women_product3_kjctud.png',
      'w4': 'https://res.cloudinary.com/dkebk2tuw/image/upload/v1779775962/women_product4_vhbl9l.png',
      'w5': 'https://res.cloudinary.com/dkebk2tuw/image/upload/v1779775974/women_product5_mygqvg.png',
      'w6': 'https://res.cloudinary.com/dkebk2tuw/image/upload/v1779775978/women_product6_s6bfto.png',
    };

    final batch = _db.batch();
    
    cloudinaryUrls.forEach((productId, url) {
      final ref = _db.collection('products').doc(productId);
      batch.update(ref, {
        'imagePath': url,
        'imageUrl': url,
      });
      print('UPDATED: $productId → $url');
    });
    
    await batch.commit();
    print('=== ALL ${cloudinaryUrls.length} PRODUCTS UPDATED ===');
  }
}
