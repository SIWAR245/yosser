import 'package:flutter/material.dart';
import 'app.dart';
import 'core/backend/firebase_bootstrap.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseBootstrap.initialize();
  runApp(const YosserApp());
}