import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'app.dart';
import 'core/di/injection.dart';

/// Application entry point.
///
/// Initialisation order:
/// 1. [WidgetsFlutterBinding] — must be first.
/// 2. [dotenv] — loads secrets from `.env` before any service uses them.
/// 3. [configureDependencies] — registers all get_it bindings.
/// 4. Firebase.initializeApp — added in feature 1.1 once platform files exist.
/// 5. [runApp] — starts the widget tree.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: '.env');

  await configureDependencies();

  // TODO(feature-1.1): Add Firebase.initializeApp() here once
  //   google-services.json / GoogleService-Info.plist are configured via
  //   `flutterfire configure`.

  runApp(const App());
}
