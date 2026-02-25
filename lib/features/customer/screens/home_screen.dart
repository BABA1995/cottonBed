import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/services/firestore_service.dart';
import '../../../../core/models/models.dart';
import 'shop_details_screen.dart';
import 'order_list_screen.dart';

class CustomerHomeScreen extends StatelessWidget {
  const CustomerHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context, listen: false);
    final firestore = Provider.of<FirestoreService>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cotton Marketplace'),
        actions: [
           IconButton(
            icon: const Icon(Icons.list_alt),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CustomerOrderListScreen())),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => auth.signOut(),
          ),
        ],
      ),
      body: FutureBuilder<List<Shop>>(
        future: firestore.getAllShops(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("No shops found nearby."));
          }

          final shops = snapshot.data!;
          return ListView.builder(
            itemCount: shops.length,
            padding: const EdgeInsets.all(8),
            itemBuilder: (context, index) {
              final shop = shops[index];
              return Card(
                elevation: 3,
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: ListTile(
                  leading: const Icon(Icons.store, size: 50, color: Colors.brown),
                  title: Text(shop.name),
                  subtitle: Text("${shop.address}\nRadius: ${shop.serviceRadiusKm.toInt()} km"),
                  isThreeLine: true,
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ShopDetailsScreen(shop: shop),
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
