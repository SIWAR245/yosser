import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../data/agri_content.dart';

class AgriProduct {
  const AgriProduct({
    required this.id,
    required this.title,
    required this.category,
    required this.quantity,
    required this.unitPrice,
    required this.location,
    required this.description,
    required this.ownerId,
    required this.status,
    required this.imagePath,
    this.imageUrl,
  });

  final String id;
  final String title;
  final String category;
  final String quantity;
  final String unitPrice;
  final String location;
  final String description;
  final String ownerId;
  final String status;
  final String imagePath;
  final String? imageUrl;

  factory AgriProduct.fromFirestore(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();

    return AgriProduct(
      id: document.id,
      title: data['title'] as String? ?? 'Produit agricole',
      category: data['category'] as String? ?? 'Biens agricoles',
      quantity: data['quantity'] as String? ?? '',
      unitPrice: data['unitPrice'] as String? ?? '',
      location: data['location'] as String? ?? '',
      description: data['description'] as String? ?? '',
      ownerId: data['ownerId'] as String? ?? '',
      status: data['status'] as String? ?? 'available',
      imagePath:
          data['imagePath'] as String? ?? 'assets/images/home_agriculture_farming.png',
      imageUrl: data['imageUrl'] as String?,
    );
  }

  factory AgriProduct.fromCatalogItem(CatalogItem item, {required String id}) {
    return AgriProduct(
      id: id,
      title: item.title,
      category: item.title,
      quantity: item.quantity,
      unitPrice: item.price,
      location: item.location,
      description: item.description,
      ownerId: 'demo',
      status: 'available',
      imagePath: item.imagePath,
    );
  }

  CatalogItem toCatalogItem() {
    return CatalogItem(
      title: title,
      imagePath: imagePath,
      description: description,
      price: unitPrice,
      quantity: quantity,
      location: location, id: '',
    );
  }
}
