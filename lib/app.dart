import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'core/routes/app_routes.dart';
import 'screens/splash/splash_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/product/product_listing_screen.dart';
import 'screens/product/product_details_screen.dart';
import 'screens/cart/cart_screen.dart';
import 'screens/checkout/checkout_screen.dart';
import 'screens/checkout/order_confirmation_screen.dart';
import 'screens/orders/order_history_screen.dart';
import 'screens/profile/profile_screen.dart';
import 'screens/profile/saved_addresses_screen.dart';
import 'screens/wishlist/wishlist_screen.dart';
import 'screens/notifications/notifications_screen.dart';
import 'screens/help/help_screen.dart';
import 'screens/profile/edit_profile_screen.dart';
import 'providers/settings_provider.dart';
import 'package:provider/provider.dart';
import 'screens/settings/settings_screen.dart';

class AureliaApp extends StatelessWidget {
  final String initialRoute;
  
  const AureliaApp({super.key, required this.initialRoute});

  @override
  Widget build(BuildContext context) {
    final settingsProvider = context.watch<SettingsProvider>();

    return MaterialApp(
      title: 'Aurelia',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: settingsProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      locale: settingsProvider.locale,
      supportedLocales: const [
        Locale('en'),
        Locale('es'),
        Locale('fr'),
        Locale('de'),
      ],
      initialRoute: initialRoute,
      routes: {
        AppRoutes.splash: (context) => const SplashScreen(),
        AppRoutes.login: (context) => const LoginScreen(),
        AppRoutes.register: (context) => const RegisterScreen(),
        AppRoutes.home: (context) => const HomeScreen(),
        AppRoutes.productListing: (context) => const ProductListingScreen(),
        AppRoutes.productDetails: (context) => const ProductDetailsScreen(),
        AppRoutes.cart: (context) => const CartScreen(),
        AppRoutes.checkout: (context) => const CheckoutScreen(),
        AppRoutes.orderConfirm: (context) => const OrderConfirmationScreen(),
        AppRoutes.orderHistory: (context) => const OrderHistoryScreen(),
        AppRoutes.profile: (context) => const ProfileScreen(),
        AppRoutes.savedAddresses: (context) => const SavedAddressesScreen(),
        AppRoutes.wishlist: (context) => const WishlistScreen(),
        AppRoutes.notifications: (context) => const NotificationsScreen(),
        AppRoutes.help: (context) => const HelpScreen(),
        AppRoutes.profileEdit: (context) => const EditProfileScreen(),
        AppRoutes.settings: (context) => const SettingsScreen(),
      },
    );
  }
}
