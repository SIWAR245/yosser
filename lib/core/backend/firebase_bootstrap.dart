import 'package:firebase_core/firebase_core.dart';

import '../../firebase_options.dart';
import 'backend_status.dart';

class FirebaseBootstrap {
  const FirebaseBootstrap._();

  static Future<void> initialize() async {
    try {
      if (!DefaultFirebaseOptions.isConfigured) {
        BackendStatus.markNotConfigured();
        return;
      }

      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      }

      BackendStatus.markReady();
    } catch (e) {
      print("Firebase Initialization Error: $e");
      BackendStatus.markNotConfigured();
    }
  }
}
