import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:yosser/features/cart/data/cart_item.dart';

import '../../../core/backend/backend_collections.dart';
import '../../../core/backend/backend_exception.dart';
import '../../../core/backend/backend_status.dart';

class OrderRepository {
  OrderRepository({this.firestoreOverride});

  final FirebaseFirestore? firestoreOverride;

  FirebaseFirestore get firestore =>
      firestoreOverride ?? FirebaseFirestore.instance;

  Future<String> createOrder({
    required String buyerId,
    required List<CartItem> items,
    required double totalAmount,
  }) async {
    _ensureReady();

    final orderData = {
      'buyerId': buyerId,
      'items': items
          .map((item) => {
        'id': item.id,
        'title': item.title,
        'imagePath': item.imagePath,
        'description': item.description,
        'unitPrice': item.unitPrice,
        'quantity': item.quantity,
        'maxQuantity': item.maxQuantity,
      })
          .toList(),
      'totalAmount': totalAmount,
      'status': 'pending_payment',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };

    final document = await firestore.collection(BackendCollections.orders).add(orderData);
    return document.id;
  }

  Future<void> markPaid(String orderId) async {
    _ensureReady();

    await firestore.collection(BackendCollections.orders).doc(orderId).update({
      'status': 'paid',
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  void _ensureReady() {
    if (!BackendStatus.isFirebaseReady) {
      throw const BackendException(
        'Firebase n’est pas encore configuré. La commande est simulée seulement.',
      );
    }
  }
}