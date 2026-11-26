// This starter keeps Firebase disabled until you connect your own Firebase project.
// Run `dart pub global activate flutterfire_cli` then `flutterfire configure`.
// Copy the generated FirebaseOptions into this file and set configured = true.
import 'package:firebase_core/firebase_core.dart';

class DefaultFirebaseOptions {
  static const bool configured = false;

  static FirebaseOptions get currentPlatform => throw UnsupportedError(
        'Firebase is not configured. Follow the Firebase setup in README.md.',
      );
}
