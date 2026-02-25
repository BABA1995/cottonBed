import 'package:cloud_firestore/cloud_firestore.dart';

class Shop {
  final String id;
  final String ownerId;
  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final double serviceRadiusKm;
  final List<String> imageUrls;

  Shop({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.serviceRadiusKm,
    required this.imageUrls,
  });

  Map<String, dynamic> toMap() {
    return {
      'ownerId': ownerId,
      'name': name,
      'address': address,
      'location': GeoPoint(latitude, longitude),
      'serviceRadiusKm': serviceRadiusKm,
      'images': imageUrls,
    };
  }

  factory Shop.fromMap(String id, Map<String, dynamic> map) {
    final GeoPoint loc = map['location'] as GeoPoint;
    return Shop(
      id: id,
      ownerId: map['ownerId'] ?? '',
      name: map['name'] ?? '',
      address: map['address'] ?? '',
      latitude: loc.latitude,
      longitude: loc.longitude,
      serviceRadiusKm: (map['serviceRadiusKm'] ?? 10).toDouble(),
      imageUrls: List<String>.from(map['images'] ?? []),
    );
  }
}

class Product {
  final String id;
  final String shopId;
  final String category; // 'mattress' or 'pillow'
  final String cottonType; // 'desi', 'kapok', 'mixed'
  final String description;
  final bool isCustomizable;

  Product({
    required this.id,
    required this.shopId,
    required this.category,
    required this.cottonType,
    required this.description,
    this.isCustomizable = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'shopId': shopId,
      'category': category,
      'cottonType': cottonType,
      'description': description,
      'isCustomizable': isCustomizable,
    };
  }

  factory Product.fromMap(String id, Map<String, dynamic> map) {
    return Product(
      id: id,
      shopId: map['shopId'] ?? '',
      category: map['category'] ?? 'mattress',
      cottonType: map['cottonType'] ?? 'mixed',
      description: map['description'] ?? '',
      isCustomizable: map['isCustomizable'] ?? true,
    );
  }
}

class OrderItem {
  final String productId;
  final String productName;
  final String cottonType;
  final String size; // '6x4', 'custom' etc
  final double length;
  final double width;
  final String instructions;

  OrderItem({
    required this.productId,
    required this.productName,
    required this.cottonType,
    required this.size,
    required this.length,
    required this.width,
    required this.instructions,
  });

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'productName': productName,
      'cottonType': cottonType,
      'size': size,
      'length': length,
      'width': width,
      'instructions': instructions,
    };
  }

  factory OrderItem.fromMap(Map<String, dynamic> map) {
    return OrderItem(
      productId: map['productId'] ?? '',
      productName: map['productName'] ?? '',
      cottonType: map['cottonType'] ?? '',
      size: map['size'] ?? '',
      length: (map['length'] ?? 0).toDouble(),
      width: (map['width'] ?? 0).toDouble(),
      instructions: map['instructions'] ?? '',
    );
  }
}

class OrderRequest {
  final String id;
  final String shopId;
  final String customerId;
  final String status; // 'pending_quote', 'quote_received', 'accepted', 'completed'
  final List<OrderItem> items;
  final double quotedPrice;
  final DateTime createdAt;

  OrderRequest({
    required this.id,
    required this.shopId,
    required this.customerId,
    required this.status,
    required this.items,
    this.quotedPrice = 0.0,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'shopId': shopId,
      'customerId': customerId,
      'status': status,
      'items': items.map((i) => i.toMap()).toList(),
      'quotedPrice': quotedPrice,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory OrderRequest.fromMap(String id, Map<String, dynamic> map) {
    return OrderRequest(
      id: id,
      shopId: map['shopId'] ?? '',
      customerId: map['customerId'] ?? '',
      status: map['status'] ?? 'pending_quote',
      items: (map['items'] as List<dynamic>?)
          ?.map((i) => OrderItem.fromMap(i))
          .toList() ?? [],
      quotedPrice: (map['quotedPrice'] ?? 0).toDouble(),
      createdAt: (map['createdAt'] as Timestamp).toDate(),
    );
  }
}
