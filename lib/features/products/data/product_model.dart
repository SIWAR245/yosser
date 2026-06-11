import 'package:cloud_firestore/cloud_firestore.dart';

class ProductModel {
  const ProductModel({
    required this.id,
    required this.title,
    required this.category,
    required this.quantity,
    required this.unitPrice,
    required this.location,
    required this.description,
    required this.imagePath,
    required this.status,
    required this.ownerId,
    this.imageUrl,
    required this.deliveryAvailable,
  });

  final String id;
  final String title;
  final String category;
  final String quantity;
  final String unitPrice;
  final String location;
  final String description;
  final String imagePath;
  final String status;
  final String ownerId;
  final String? imageUrl;
  final bool deliveryAvailable;

  factory ProductModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return ProductModel(
      id: doc.id,
      title: data['title'] as String? ?? '',
      category: data['category'] as String? ?? '',
      quantity: data['quantity'] as String? ?? '',
      unitPrice: data['unitPrice'] as String? ?? '',
      location: data['location'] as String? ?? '',
      description: data['description'] as String? ?? '',
      imagePath: data['imagePath'] as String? ?? 'assets/images/home_agriculture_farming.png',
      status: data['status'] as String? ?? 'available',
      ownerId: data['ownerId'] as String? ?? '',
      imageUrl: data['imageUrl'] as String?,
      deliveryAvailable: data['deliveryAvailable'] as bool? ?? false,
    );
  }
}