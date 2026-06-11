import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/backend/backend_collections.dart';
import '../../../core/backend/backend_exception.dart';
import '../../../core/backend/backend_status.dart';
import 'app_user.dart';

class AuthService {
  AuthService({this.authOverride, this.firestoreOverride});

  final FirebaseAuth? authOverride;
  final FirebaseFirestore? firestoreOverride;

  FirebaseAuth get auth => authOverride ?? FirebaseAuth.instance;
  FirebaseFirestore get firestore =>
      firestoreOverride ?? FirebaseFirestore.instance;

  User? get currentUser {
    if (!BackendStatus.isFirebaseReady) {
      return null;
    }

    return auth.currentUser;
  }

  Stream<User?> authStateChanges() {
    if (!BackendStatus.isFirebaseReady) {
      return const Stream.empty();
    }

    return auth.authStateChanges();
  }

  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    _ensureReady();

    try {
      return await auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (error) {
      throw BackendException(_authMessage(error));
    }
  }

  Future<UserCredential> signUp({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String phone,
    required String role,
    required String region,
    required String city,
  }) async {
    _ensureReady();

    try {
      final credential = await auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final user = credential.user;
      if (user == null) {
        throw const BackendException(
          'Compte créé, mais utilisateur introuvable.',
        );
      }

      final fullName = '$firstName $lastName'.trim();
      await user.updateDisplayName(fullName);

      final appUser = AppUser(
        uid: user.uid,
        firstName: firstName.trim(),
        lastName: lastName.trim(),
        email: email.trim(),
        phone: phone.trim(),
        role: role,
        region: region,
        city: city.trim(),
      );

      await firestore
          .collection(BackendCollections.users)
          .doc(user.uid)
          .set(appUser.toCreateMap(), SetOptions(merge: true));

      return credential;
    } on FirebaseAuthException catch (error) {
      throw BackendException(_authMessage(error));
    }
  }

  Future<void> signOut() async {
    if (!BackendStatus.isFirebaseReady) {
      return;
    }

    await auth.signOut();
  }

  void _ensureReady() {
    if (!BackendStatus.isFirebaseReady) {
      throw const BackendException(
        'Firebase n’est pas encore configuré. Lance flutterfire configure puis active DefaultFirebaseOptions.isConfigured.',
      );
    }
  }

  String _authMessage(FirebaseAuthException error) {
    return switch (error.code) {
      'invalid-email' => 'Email invalide.',
      'user-disabled' => 'Ce compte est désactivé.',
      'user-not-found' => 'Aucun compte trouvé avec cet email.',
      'wrong-password' => 'Mot de passe incorrect.',
      'email-already-in-use' => 'Cet email est déjà utilisé.',
      'weak-password' => 'Mot de passe trop faible.',
      'operation-not-allowed' => 'Active Email/Password dans Firebase Auth.',
      _ => error.message ?? 'Erreur Firebase Auth.',
    };
  }
}
