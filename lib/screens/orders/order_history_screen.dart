import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/firestore_service.dart';

class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    
    if (uid == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Order History')),
        body: const Center(child: Text('Please login')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order History'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: FirestoreService().getUserOrders(uid),
        builder: (context, snapshot) {
          // Error state
          if (snapshot.hasError) {
            print('Order history error: ${snapshot.error}');
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, 
                       size: 48, color: Colors.red),
                  const SizedBox(height: 16),
                  const Text('Error loading orders'),
                  Text('${snapshot.error}', 
                       style: const TextStyle(fontSize: 12, 
                                       color: Colors.grey)),
                ],
              ),
            );
          }
          
          // Loading state
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          final orders = snapshot.data ?? [];
          
          // Empty state
          if (orders.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shopping_bag_outlined, 
                       size: 64, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  const Text('No orders yet',
                       style: TextStyle(fontSize: 18, 
                                       color: Colors.grey)),
                  const SizedBox(height: 8),
                  const Text('Your order history will appear here',
                       style: TextStyle(color: Colors.grey)),
                ],
              ),
            );
          }
          
          // Orders list
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];
              final orderId = order['orderId'] ?? '';
              final createdAt = order['createdAt'];
              final rawTotal = order['totalAmount'] ?? order['total'] ?? order['amount'] ?? 0;
              final total = (rawTotal is int) ? rawTotal.toDouble() : (rawTotal as num).toDouble();
              final status = order['status'] ?? 'pending';
              final items = order['items'] as List? ?? [];
              
              // Format date
              String dateStr = '';
              if (createdAt != null) {
                final date = (createdAt as Timestamp).toDate();
                dateStr = '${date.day} ${_monthName(date.month)} ${date.year}';
              }
              
              // Status color
              Color statusColor = Colors.orange;
              if (status == 'delivered') statusColor = Colors.green;
              if (status == 'cancelled') statusColor = Colors.red;
              
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: 
                            MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Order #${orderId.substring(0, 8).toUpperCase()}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: statusColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              status.toUpperCase(),
                              style: TextStyle(
                                color: statusColor,
                                fontSize: 11,
                                fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(dateStr,
                           style: const TextStyle(color: Colors.grey)),
                      const SizedBox(height: 4),
                      Text('${items.length} item(s)',
                           style: const TextStyle(color: Colors.grey)),
                      const Divider(height: 20),
                      Row(
                        mainAxisAlignment: 
                            MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Total',
                               style: TextStyle(
                                 fontWeight: FontWeight.w500)),
                          Text(
                            'Rs.${total.toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.pink),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
  
  String _monthName(int month) {
    const months = ['Jan','Feb','Mar','Apr','May','Jun',
                    'Jul','Aug','Sep','Oct','Nov','Dec'];
    return months[month - 1];
  }
}
