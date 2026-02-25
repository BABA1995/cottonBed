import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/services/firestore_service.dart';
import '../../../../core/models/models.dart';

class CustomerOrderListScreen extends StatelessWidget {
  const CustomerOrderListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context, listen: false);
    final firestore = Provider.of<FirestoreService>(context, listen: false);
    final user = auth.currentUser;

    if (user == null) return const Center(child: Text("Login required"));

    return Scaffold(
      appBar: AppBar(title: const Text("My Orders")),
      body: StreamBuilder<List<OrderRequest>>(
        stream: firestore.getCustomerOrders(user.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("No orders yet."));
          }

          final orders = snapshot.data!;
          return ListView.builder(
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];
              final item = order.items.first; // MVP: Single item orders
              
              Color statusColor = Colors.grey;
              String statusText = order.status.replaceAll('_', ' ').toUpperCase();
              if (order.status == 'quote_received') statusColor = Colors.blue;
              if (order.status == 'accepted' || order.status == 'completed') statusColor = Colors.green;

              return Card(
                margin: const EdgeInsets.all(8),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("Order #${order.id.substring(0, 5)}", 
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                          Text(DateFormat('MM/dd HH:mm').format(order.createdAt)),
                        ],
                      ),
                      const Divider(),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(item.productName),
                        subtitle: Text("Size: ${item.length}x${item.width} ft\nNote: ${item.instructions}"),
                      ),
                      const Divider(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                           Chip(
                             label: Text(statusText, style: const TextStyle(color: Colors.white, fontSize: 12)),
                             backgroundColor: statusColor,
                           ),
                           if (order.status == 'quote_received')
                             Column(
                               crossAxisAlignment: CrossAxisAlignment.end,
                               children: [
                                 Text("Price: ₹${order.quotedPrice}", 
                                   style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green)),
                                 ElevatedButton(
                                   onPressed: () {
                                     // Accept Quote Logic (Update status to accepted)
                                     firestore.updateOrder(order.id, {'status': 'accepted'});
                                   },
                                   child: const Text("Accept & Pay COD"),
                                 )
                               ],
                             )
                           else if (order.quotedPrice > 0)
                              Text("Price: ₹${order.quotedPrice}", style: const TextStyle(fontWeight: FontWeight.bold)),
                        ],
                      )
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
}
