import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/services/firestore_service.dart';
import '../../../../core/models/models.dart';
import 'add_product_screen.dart';

class ProductListScreen extends StatelessWidget {
  final String shopId;

  const ProductListScreen({super.key, required this.shopId});

  @override
  Widget build(BuildContext context) {
    final firestore = Provider.of<FirestoreService>(context, listen: false);

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AddProductScreen(shopId: shopId),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<List<Product>>(
        stream: firestore.getShopProducts(shopId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
             return const Center(child: Text("No products yet. Add one!"));
          }

          final products = snapshot.data!;
          return ListView.builder(
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index];
              return Card(
                margin: const EdgeInsets.all(8),
                child: ListTile(
                  leading: const Icon(Icons.bed, size: 40),
                  title: Text("${product.category.toUpperCase()} - ${product.cottonType}"),
                  subtitle: Text(product.description),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => firestore.deleteProduct(product.id),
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
