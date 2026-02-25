import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../../core/services/firestore_service.dart';
import '../../../../core/models/models.dart';
import 'order_detail_screen_owner.dart';

class ShopOrderListScreen extends StatelessWidget {
  final String shopId;
  const ShopOrderListScreen({super.key, required this.shopId});

  @override
  Widget build(BuildContext context) {
    final firestore = Provider.of<FirestoreService>(context, listen: false);

    return Scaffold(
      body: StreamBuilder<List<OrderRequest>>(
        stream: firestore.getShopOrders(shopId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("No orders received yet."));
          }

          final orders = snapshot.data!;
          return ListView.builder(
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];
              final item = order.items.first;
              
              Color statusColor = Colors.grey;
              if (order.status == 'pending_quote') statusColor = Colors.orange;
              if (order.status == 'quote_received') statusColor = Colors.blue;
              if (order.status == 'accepted') statusColor = Colors.green;

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                child: ListTile(
                  title: Text("Order #${order.id.substring(0, 4)} - ${item.productName}"),
                  subtitle: Text(DateFormat('MMM dd, HH:mm').format(order.createdAt)),
                  trailing: Chip(
                    label: Text(order.status.replaceAll('_', ' ').toUpperCase(), style: const TextStyle(fontSize: 10)),
                    backgroundColor: statusColor.withOpacity(0.2),
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ShopOrderDetailScreen(order: order),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
