import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/backend/backend_collections.dart';
import '../../../core/backend/backend_exception.dart';
import '../../../core/backend/backend_status.dart';
import 'message_model.dart';

class MessageRepository {
  MessageRepository({this.firestoreOverride});

  final FirebaseFirestore? firestoreOverride;

  FirebaseFirestore get firestore =>
      firestoreOverride ?? FirebaseFirestore.instance;

  Future<String> getOrCreateConversation({
    required String currentUserId,
    required String otherUserId,
  }) async {
    _ensureReady();

    // Check if conversation already exists
    final query = await firestore
        .collection(BackendCollections.conversations)
        .where('participants', arrayContains: currentUserId)
        .get();

    for (final doc in query.docs) {
      final participants = List<String>.from(doc['participants']);
      if (participants.contains(otherUserId)) {
        return doc.id;
      }
    }

    // Create new conversation
    final document = await firestore
        .collection(BackendCollections.conversations)
        .add({
      'participants': [currentUserId, otherUserId],
      'lastMessage': '',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    return document.id;
  }

  Future<void> sendMessage({
    required String conversationId,
    required String senderId,
    required String text,
  }) async {
    _ensureReady();

    final conversation = firestore
        .collection(BackendCollections.conversations)
        .doc(conversationId);

    await conversation.collection(BackendCollections.messages).add({
      'senderId': senderId,
      'text': text.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    });

    await conversation.update({
      'lastMessage': text.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<Message>> watchMessages(String conversationId) {
    _ensureReady();

    return firestore
        .collection(BackendCollections.conversations)
        .doc(conversationId)
        .collection(BackendCollections.messages)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Message.fromFirestore(doc)).toList());
  }

  Stream<List<Map<String, dynamic>>> watchContacts() {
    _ensureReady();
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;

    return firestore
        .collection(BackendCollections.users)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .where((doc) => doc.id != currentUserId)
          .map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    });
  }

  void _ensureReady() {
    if (!BackendStatus.isFirebaseReady) {
      throw const BackendException(
        'Firebase n’est pas encore configuré. Le chat reste simulé.',
      );
    }
  }
}
