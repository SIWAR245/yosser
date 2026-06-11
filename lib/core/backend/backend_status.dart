class BackendStatus {
  const BackendStatus._();

  static bool _firebaseConfigured = false;
  static bool _firebaseInitialized = false;

  static bool get isFirebaseConfigured => _firebaseConfigured;
  static bool get isFirebaseReady =>
      _firebaseConfigured && _firebaseInitialized;

  static void markNotConfigured() {
    _firebaseConfigured = false;
    _firebaseInitialized = false;
  }

  static void markReady() {
    _firebaseConfigured = true;
    _firebaseInitialized = true;
  }
}
