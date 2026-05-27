import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';
import 'providers/user_provider.dart';
import 'providers/settings_provider.dart';
import 'core/routes/app_routes.dart';
import 'core/constants/app_products.dart';
import 'models/product_model.dart';
import 'app.dart';

Future<void> _migrateProducts() async {
  print("Starting migration...");
  final firestore = FirebaseFirestore.instance;
  
  final Map<String, List<ProductModel>> categories = {
    'Women': AppProducts.womenProducts,
    'Men': AppProducts.menProducts,
    'Kids': AppProducts.kidsProducts,
  };
  
  for (final entry in categories.entries) {
    final categoryName = entry.key;
    final products = entry.value;

    for (final product in products) {
      final data = {
        'id': product.id,
        'name': product.name,
        'brand': product.brand,
        'price': product.price,
        'imagePath': product.imagePath,
        'description': product.description,
        'rating': product.rating,
        'reviewCount': product.reviewCount,
        'sizes': product.sizes,
        // Store color values as integers
        'colors': product.colors.map((c) => c.value).toList(),
        'category': categoryName, // Added missing category field
      };
      await firestore.collection('products').doc(product.id).set(data);
    }
  }
  print("Upload complete");
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  // ONE-TIME MIGRATION: uncomment the line below to run the migration, then comment it out again.
  // await _migrateProducts();
  
  final initialRoute = FirebaseAuth.instance.currentUser != null ? AppRoutes.home : AppRoutes.splash;

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
      ],
      child: AureliaApp(initialRoute: initialRoute),
    ),
  );
}
