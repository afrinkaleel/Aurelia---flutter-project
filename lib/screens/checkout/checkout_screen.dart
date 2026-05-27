import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/routes/app_routes.dart';
import '../../providers/settings_provider.dart';
import '../../services/firestore_service.dart';
import '../../models/cart_model.dart';
import 'package:provider/provider.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  int _selectedPayment = 0; // 0 = Credit Card, 1 = Cash on Delivery
  bool _isLoading = false;
  final FirestoreService _firestoreService = FirestoreService();

  // Controllers for form fields
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _address1Controller;
  late TextEditingController _address2Controller;
  late TextEditingController _cityController;
  late TextEditingController _zipController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _phoneController = TextEditingController();
    _address1Controller = TextEditingController();
    _address2Controller = TextEditingController();
    _cityController = TextEditingController();
    _zipController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _address1Controller.dispose();
    _address2Controller.dispose();
    _cityController.dispose();
    _zipController.dispose();
    super.dispose();
  }

  Future<void> _placeOrder(List<Map<String, dynamic>> cartItems, double totalAmount) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    if (_nameController.text.isEmpty || _address1Controller.text.isEmpty || _phoneController.text.isEmpty || _cityController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill all required fields')));
      return;
    }

    setState(() => _isLoading = true);

    try {
      final orderId = await _firestoreService.placeOrder(
        userId: user.uid,
        cartItems: cartItems,
        totalAmount: totalAmount,
        deliveryName: _nameController.text.trim(),
        deliveryAddress: '${_address1Controller.text.trim()}, ${_address2Controller.text.trim()}, ${_cityController.text.trim()} ${_zipController.text.trim()}',
        deliveryPhone: _phoneController.text.trim(),
        paymentMethod: _selectedPayment == 0 ? 'Card' : 'Cash on Delivery',
      );

      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: const Icon(Icons.check_circle, color: Colors.green, size: 60),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Order Placed Successfully! 🎉', style: GoogleFonts.dmSans(fontWeight: FontWeight.bold, fontSize: 18), textAlign: TextAlign.center),
                const SizedBox(height: 10),
                Text('Order ID:\n$orderId', style: GoogleFonts.dmSans(fontSize: 14, color: Colors.grey), textAlign: TextAlign.center),
              ],
            ),
            actions: [
              Center(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context); // Close dialog
                    Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false); // Go home
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFB5294E),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))
                  ),
                  child: Text('Back to Home', style: GoogleFonts.dmSans(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settingsProvider = context.watch<SettingsProvider>();
    final user = FirebaseAuth.instance.currentUser;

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
          'Checkout',
          style: GoogleFonts.dmSans(
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: Theme.of(context).textTheme.titleLarge?.color,
          ),
        ),
        centerTitle: false,
      ),
      body: user == null 
        ? const Center(child: Text("Please login first"))
        : StreamBuilder<List<Map<String, dynamic>>>(
            stream: _firestoreService.getCartItems(user.uid),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator(color: Color(0xFFB5294E)));
              }
              final cartItems = snapshot.data ?? [];
              final subtotal = cartItems.fold(0.0, (sum, item) => sum + ((item['price'] ?? 0.0) * (item['quantity'] ?? 1)));
              final total = subtotal;

              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── SECTION 1: DELIVERY DETAILS ──────────────────────────
                    Text(
                      'Delivery Details',
                      style: GoogleFonts.dmSans(
                        fontWeight: FontWeight.bold,
                        fontSize: 22,
                        color: Theme.of(context).textTheme.titleLarge?.color,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Theme.of(context).dividerColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildInputField('FULL NAME', 'John Doe', _nameController, TextInputType.name),
                          _buildInputField('PHONE NUMBER', '+1 (555) 000-0000', _phoneController, TextInputType.phone),
                          _buildInputField('ADDRESS LINE 1', 'Street name and number', _address1Controller, TextInputType.streetAddress),
                          _buildInputField('ADDRESS LINE 2 (OPTIONAL)', 'Apartment, suite, unit, etc.', _address2Controller, TextInputType.streetAddress),
                          Row(
                            children: [
                              Expanded(
                                flex: 1,
                                child: _buildInputField('CITY', 'New York', _cityController, TextInputType.text),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                flex: 1,
                                child: _buildInputField('POSTAL CODE', '10001', _zipController, TextInputType.number),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // ── SECTION 2: PAYMENT METHOD ────────────────────────────
                    const SizedBox(height: 28),
                    Text(
                      'Payment Method',
                      style: GoogleFonts.dmSans(
                        fontWeight: FontWeight.bold,
                        fontSize: 22,
                        color: Theme.of(context).textTheme.titleLarge?.color,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildPaymentCard(
                      index: 0,
                      icon: Icons.credit_card,
                      title: 'Credit Card',
                      subtitle: 'Visa, Mastercard, Amex',
                      selectedBg: const Color(0xFFFFE8EE),
                      iconColor: const Color(0xFFB5294E),
                    ),
                    _buildPaymentCard(
                      index: 1,
                      icon: Icons.payments_outlined,
                      title: 'Cash on Delivery',
                      subtitle: 'Pay when you receive',
                      selectedBg: const Color(0xFFF5F5F5),
                      iconColor: const Color(0xFF888888),
                    ),

                    // ── SECTION 3: ORDER SUMMARY ─────────────────────────────
                    const SizedBox(height: 28),
                    Text(
                      'Order Summary',
                      style: GoogleFonts.dmSans(
                        fontWeight: FontWeight.bold,
                        fontSize: 22,
                        color: Theme.of(context).textTheme.titleLarge?.color,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ...cartItems.map((item) => _buildOrderSummaryItem(
                      item['image'] ?? '',
                      item['name'] ?? '',
                      'Qty: ${item['quantity'] ?? 1}',
                      settingsProvider.formatPrice((item['price'] ?? 0.0) * (item['quantity'] ?? 1)),
                    )),
                    if (cartItems.isNotEmpty) const Divider(color: Color(0xFFEEEEEE), height: 1),
                    const SizedBox(height: 16),
                    _buildSummaryRow('Subtotal', settingsProvider.formatPrice(subtotal)),
                    const SizedBox(height: 8),
                    _buildSummaryRow('Shipping', 'Free'),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Divider(color: Color(0xFFEEEEEE), height: 1),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Total',
                          style: GoogleFonts.dmSans(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).textTheme.titleLarge?.color,
                          ),
                        ),
                        Text(
                          settingsProvider.formatPrice(total),
                          style: GoogleFonts.dmSans(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFFB5294E),
                          ),
                        ),
                      ],
                    ),

                    // ── PLACE ORDER ──────────────────────────────────────────
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      height: 58,
                      child: ElevatedButton(
                        onPressed: _isLoading || cartItems.isEmpty ? null : () => _placeOrder(cartItems, total),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFB5294E),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                          elevation: 0,
                          disabledBackgroundColor: Colors.grey,
                        ),
                        child: _isLoading 
                            ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.lock_outline, color: Colors.white, size: 20),
                                  const SizedBox(width: 10),
                                  Text(
                                    'Place Order',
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
                    const SizedBox(height: 12),
                    Center(
                      child: Text(
                        'SECURE ENCRYPTED TRANSACTION',
                        style: GoogleFonts.dmSans(
                          fontSize: 10,
                          color: const Color(0xFFAAAAAA),
                          fontWeight: FontWeight.w500,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }
          ),
    );
  }

  Widget _buildInputField(String label, String hint, TextEditingController controller, TextInputType type) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.dmSans(
            fontWeight: FontWeight.w600,
            fontSize: 11,
            color: const Color(0xFF888888),
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          height: 52,
          margin: const EdgeInsets.only(bottom: 14),
          child: TextField(
            controller: controller,
            keyboardType: type,
            style: GoogleFonts.dmSans(fontSize: 14, color: Theme.of(context).textTheme.bodyLarge?.color),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: GoogleFonts.dmSans(fontSize: 14, color: const Color(0xFFAAAAAA)),
              filled: true,
              fillColor: Theme.of(context).brightness == Brightness.dark ? Colors.white10 : const Color(0xFFF0F0F0),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentCard({
    required int index,
    required IconData icon,
    required String title,
    required String subtitle,
    required Color selectedBg,
    required Color iconColor,
  }) {
    final bool isSelected = _selectedPayment == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedPayment = index),
      child: Container(
        padding: const EdgeInsets.all(16),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? const Color(0xFFB5294E) : Theme.of(context).dividerColor,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: isSelected ? selectedBg : const Color(0xFFF5F5F5),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: isSelected ? iconColor : const Color(0xFF888888), size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.dmSans(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: GoogleFonts.dmSans(fontSize: 13, color: const Color(0xFF888888)),
                  ),
                ],
              ),
            ),
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? const Color(0xFFB5294E) : Colors.transparent,
                border: isSelected ? null : Border.all(color: const Color(0xFFDDDDDD), width: 1.5),
              ),
              child: isSelected ? const Icon(Icons.check, color: Colors.white, size: 14) : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderSummaryItem(String image, String name, String detail, String price) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.asset(
              image,
              width: 72,
              height: 80,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                width: 72,
                height: 80,
                color: const Color(0xFFEEEEEE),
                child: const Icon(Icons.image, color: Color(0xFFAAAAAA)),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: GoogleFonts.dmSans(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  detail,
                  style: GoogleFonts.dmSans(fontSize: 13, color: const Color(0xFF888888)),
                ),
              ],
            ),
          ),
          Text(
             price,
            style: GoogleFonts.dmSans(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: Theme.of(context).textTheme.bodyLarge?.color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.dmSans(fontSize: 14, color: const Color(0xFF888888)),
        ),
        Text(
          value,
          style: GoogleFonts.dmSans(fontSize: 14, color: Theme.of(context).textTheme.bodyLarge?.color),
        ),
      ],
    );
  }
}
