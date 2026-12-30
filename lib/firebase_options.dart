// PLACEHOLDER — replaced automatically when Mohamed runs:
//   flutterfire configure
// in this project folder. No real Firebase keys belong in this file
// until then, and no tokens/secrets ever go in chat or the repo.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'Firebase is not configured yet. Run `flutterfire configure` first.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
      case TargetPlatform.iOS:
        throw UnsupportedError(
          'Firebase is not configured yet. Run `flutterfire configure` first.',
        );
      default:
        throw UnsupportedError(
          'Firebase is not configured yet. Run `flutterfire configure` first.',
        );
    }
  }
}
