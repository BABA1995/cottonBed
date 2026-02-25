import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/services/firestore_service.dart';
import '../../../../core/models/models.dart';
import 'create_shop_screen.dart';
import 'product_list_screen.dart';
import 'shop_order_list_screen.dart';

class ShopDashboardScreen extends StatefulWidget {
  const ShopDashboardScreen({super.key});

  @override
  State<ShopDashboardScreen> createState() => _ShopDashboardScreenState();
}

class _ShopDashboardScreenState extends State<ShopDashboardScreen> {
  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context, listen: false);
    final firestore = Provider.of<FirestoreService>(context, listen: false);
    final user = auth.currentUser;

    if (user == null) return const Center(child: Text("Not Logged In"));

    return FutureBuilder<Shop?>(
      future: firestore.getShopByOwnerId(user.uid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        final shop = snapshot.data;

        if (shop == null) {
          // No Shop Found - prompt creation
          return Scaffold(
            appBar: AppBar(title: const Text('Welcome Shop Owner')),
            body: Center(
               child: Column(
                 mainAxisAlignment: MainAxisAlignment.center,
                 children: [
                   const Text("You haven't set up your shop yet."),
                   const SizedBox(height: 20),
                   ElevatedButton(
                     onPressed: () {
                       Navigator.push(
                         context,
                         MaterialPageRoute(builder: (_) => const CreateShopScreen()),
                       ).then((_) => setState(() {})); // Refresh on return
                     },
                     child: const Text("Create My Shop"),
                   )
                 ],
               ),
            ),
          );
        }

        // Shop Exists - Show Dashboard
        return DefaultTabController(
          length: 2,
          child: Scaffold(
            appBar: AppBar(
              title: Text(shop.name),
              bottom: const TabBar(
                tabs: [
                  Tab(text: "Orders"),
                  Tab(text: "Products"),
                ],
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.logout),
                  onPressed: () => auth.signOut(),
                ),
              ],
            ),
            body: TabBarView(
              children: [
                ShopOrderListScreen(shopId: shop.id),
                ProductListScreen(shopId: shop.id),
              ],
            ),
          ),
        );
      },
    );
  }
}
