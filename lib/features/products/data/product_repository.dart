import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/backend/backend_collections.dart';
import '../../../core/backend/backend_exception.dart';
import '../../../core/backend/backend_status.dart';
import 'agri_product.dart';
import 'product_draft.dart';

class ProductRepository {
  ProductRepository({this.firestoreOverride});

  final FirebaseFirestore? firestoreOverride;

  FirebaseFirestore get firestore =>
      firestoreOverride ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _products =>
      firestore.collection(BackendCollections.products);

  Future<String> createProduct(ProductDraft draft) async {
    _ensureReady();

    final document = await _products.add(draft.toCreateMap());
    return document.id;
  }

  Stream<List<AgriProduct>> watchLatestProducts() {
    _ensureReady();

    return _products
        .orderBy('createdAt', descending: true)
        .limit(30)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(AgriProduct.fromFirestore).toList());
  }

  Stream<List<AgriProduct>> watchProductsByCategory(String category) {
    _ensureReady();

    return _products
        .where('category', isEqualTo: category)
        .orderBy('createdAt', descending: true)
        .limit(30)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(AgriProduct.fromFirestore).toList());
  }

  Future<void> markUnavailable(String productId) async {
    _ensureReady();

    await _products.doc(productId).update({
      'status': 'unavailable',
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  void _ensureReady() {
    if (!BackendStatus.isFirebaseReady) {
      throw const BackendException(
        'Firebase n’est pas encore configuré. Le produit reste en mode démo.',
      );
    }
  }
}
