// Placeholder so the project analyzes, tests and builds without a Firebase
// project. Copy to lib/firebase_options.dart, or generate a real one with
// `flutterfire configure`. Sign-in does not work with these values.
import 'package:firebase_core/firebase_core.dart';

class DefaultFirebaseOptions {
  static const FirebaseOptions currentPlatform = FirebaseOptions(
    apiKey: 'placeholder',
    appId: '1:000000000000:android:0000000000000000',
    messagingSenderId: '000000000000',
    projectId: 'placeholder',
  );
}
