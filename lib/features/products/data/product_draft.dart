import 'package:cloud_firestore/cloud_firestore.dart';

class ProductDraft {
  const ProductDraft({
    required this.title,
    required this.category,
    required this.quantity,
    required this.unitPrice,
    required this.location,
    required this.description,
    required this.ownerId,
    this.imageUrl,
    required this.deliveryAvailable,
  });

  final String title;
  final String category;
  final String quantity;
  final String unitPrice;
  final String location;
  final String description;
  final String ownerId;
  final String? imageUrl;
  final bool deliveryAvailable;

  Map<String, Object?> toCreateMap() {
    return {
      'title': title.trim(),
      'category': category.trim(),
      'quantity': quantity.trim(),
      'unitPrice': unitPrice.trim(),
      'location': location.trim(),
      'description': description.trim(),
      'ownerId': ownerId,
      'status': 'available',
      'imagePath': 'assets/images/home_agriculture_farming.png',
      'imageUrl': imageUrl,
      'deliveryAvailable': deliveryAvailable,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}