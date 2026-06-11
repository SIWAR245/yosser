import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;

class DefaultFirebaseOptions {
  const DefaultFirebaseOptions._();

  static const bool isConfigured = true;

  static FirebaseOptions get currentPlatform {
    if (!isConfigured) {
      throw UnsupportedError(
        'Firebase is not configured yet. Run flutterfire configure.',
      );
    }

    if (kIsWeb) {
      return web;
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      default:
        throw UnsupportedError('Firebase is not configured for this platform.');
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCI1u9JMUDse1CTw9ir34V9t07Kh8wkZ1Q',
    appId: '1:876935663305:web:446f40d0885b94971cc718',
    messagingSenderId: '876935663305',
    projectId: 'yosser-2c657',
    authDomain: 'yosser-2c657.firebaseapp.com',
    storageBucket: 'yosser-2c657.firebasestorage.app',
    measurementId: 'G-30QVQKGYKF',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCHy-0usZr2gwaqeEIJb5qY4hVXChTbJtE',
    appId: '1:876935663305:android:01ae9321d1f2993f1cc718',
    messagingSenderId: '876935663305',
    projectId: 'yosser-2c657',
    storageBucket: 'yosser-2c657.firebasestorage.app',
  );
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCwFVFNVXnjklnycNEyK0_GzUsN9QsHpcg',
    appId: '1:876935663305:ios:b7a6fbec7f22344d1cc718',
    messagingSenderId: '876935663305',
    projectId: 'yosser-2c657',
    storageBucket: 'yosser-2c657.firebasestorage.app',
    iosBundleId: 'com.yosser.yosser',
  );
  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyCwFVFNVXnjklnycNEyK0_GzUsN9QsHpcg',
    appId: '1:876935663305:ios:b7a6fbec7f22344d1cc718',
    messagingSenderId: '876935663305',
    projectId: 'yosser-2c657',
    storageBucket: 'yosser-2c657.firebasestorage.app',
    iosBundleId: 'com.yosser.yosser',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyCI1u9JMUDse1CTw9ir34V9t07Kh8wkZ1Q',
    appId: '1:876935663305:web:6d25939cab98ab5f1cc718',
    messagingSenderId: '876935663305',
    projectId: 'yosser-2c657',
    authDomain: 'yosser-2c657.firebaseapp.com',
    storageBucket: 'yosser-2c657.firebasestorage.app',
    measurementId: 'G-H7GSYQDEM0',
  );
}
