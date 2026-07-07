import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'app.dart';
import 'core/di/injection.dart';
import 'firebase_options.dart';

/// Application entry point.
///
/// Initialisation order:
/// 1. [WidgetsFlutterBinding] — must be first.
/// 2. [dotenv] — loads secrets from `.env` before any service uses them.
/// 3. Firebase.initializeApp — initialises Firebase.
/// 4. [configureDependencies] — registers all get_it bindings.
/// 5. [runApp] — starts the widget tree.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: '.env');

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await configureDependencies();

  runApp(const App());
}
