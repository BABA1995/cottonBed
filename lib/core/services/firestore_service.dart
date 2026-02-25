import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/models.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // --- Shop Management ---

  // Check if user has a shop
  Future<Shop?> getShopByOwnerId(String ownerId) async {
    final snapshot = await _db
        .collection('shops')
        .where('ownerId', isEqualTo: ownerId)
        .limit(1)
        .get();

    if (snapshot.docs.isNotEmpty) {
      return Shop.fromMap(snapshot.docs.first.id, snapshot.docs.first.data());
    }
    return null;
  }

  // Create a new shop
  Future<void> createShop(Shop shop) async {
    // Generate a new ID if not provided, or let Firestore do it.
    // Here we assume shop.id is empty initially.
    await _db.collection('shops').add(shop.toMap());
  }

  // Update shop
  Future<void> updateShop(String shopId, Map<String, dynamic> data) async {
    await _db.collection('shops').doc(shopId).update(data);
  }

  // --- Product Management ---

  Stream<List<Product>> getShopProducts(String shopId) {
    return _db
        .collection('products')
        .where('shopId', isEqualTo: shopId)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Product.fromMap(doc.id, doc.data()))
            .toList());
  }

  Future<void> addProduct(Product product) async {
    await _db.collection('products').add(product.toMap());
  }
  
  Future<void> deleteProduct(String productId) async {
    await _db.collection('products').doc(productId).delete();
  }

  // --- Customer Discovery ---

  Future<List<Shop>> getAllShops() async {
    // Ideally use GeoFlutterFire for radius, but for MVP fetching all (small scale)
    final snapshot = await _db.collection('shops').get();
    return snapshot.docs.map((doc) => Shop.fromMap(doc.id, doc.data())).toList();
  }

  // --- Order Management ---

  Future<void> createOrder(OrderRequest order) async {
    await _db.collection('orders').add(order.toMap());
  }

  // Get Orders for Shop Owner
  Stream<List<OrderRequest>> getShopOrders(String shopId) {
    return _db
        .collection('orders')
        .where('shopId', isEqualTo: shopId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => OrderRequest.fromMap(doc.id, doc.data()))
            .toList());
  }

  // Get Orders for Customer
  Stream<List<OrderRequest>> getCustomerOrders(String customerId) {
    return _db
        .collection('orders')
        .where('customerId', isEqualTo: customerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => OrderRequest.fromMap(doc.id, doc.data()))
            .toList());
  }

  // Update Order Status/Price
  Future<void> updateOrder(String orderId, Map<String, dynamic> data) async {
    await _db.collection('orders').doc(orderId).update(data);
  }
}
