import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return const FirebaseOptions(
        apiKey: "AIzaSyAg8vpOks5xgA9RKtpIx_5EVcBojLzw6po",
        authDomain: "mental-health-monitering-app.firebaseapp.com",
        projectId: "mental-health-monitering-app",
        storageBucket: "mental-health-monitering-app.firebasestorage.app",
        messagingSenderId: "871402910145",
        appId: "1:871402910145:web:a3c5d0c01d7aece7cc7f40",
      );
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return const FirebaseOptions(
          apiKey: "AIzaSyAg8vpOks5xgA9RKtpIx_5EVcBojLzw6po",
          appId: "1:871402910145:android:d7ab2e301deada20cc7f40",
          messagingSenderId: "871402910145",
          projectId: "mental-health-monitering-app",
          storageBucket: "mental-health-monitering-app.firebasestorage.app",
        );

      case TargetPlatform.iOS:
        return const FirebaseOptions(
          apiKey: "AIzaSyAg8vpOks5xgA9RKtpIx_5EVcBojLzw6po",
          appId: "1:871402910145:ios:d1b490d51142ec4acc7f40",
          messagingSenderId: "871402910145",
          projectId: "mental-health-monitering-app",
          storageBucket: "mental-health-monitering-app.firebasestorage.app",
          iosBundleId: "com.example.mentalHealthMoniteringApp",
        );

      case TargetPlatform.windows:
        return const FirebaseOptions(
          apiKey: "AIzaSyAg8vpOks5xgA9RKtpIx_5EVcBojLzw6po",
          authDomain: "mental-health-monitering-app.firebaseapp.com",
          projectId: "mental-health-monitering-app",
          storageBucket: "mental-health-monitering-app.firebasestorage.app",
          messagingSenderId: "871402910145",
          appId: "1:871402910145:web:a3c5d0c01d7aece7cc7f40",
        );

      case TargetPlatform.macOS:
        return const FirebaseOptions(
          apiKey: "AIzaSyAg8vpOks5xgA9RKtpIx_5EVcBojLzw6po",
          authDomain: "mental-health-monitering-app.firebaseapp.com",
          projectId: "mental-health-monitering-app",
          storageBucket: "mental-health-monitering-app.firebasestorage.app",
          messagingSenderId: "871402910145",
          appId: "1:871402910145:web:a3c5d0c01d7aece7cc7f40",
        );

      case TargetPlatform.linux:
        return const FirebaseOptions(
          apiKey: "AIzaSyAg8vpOks5xgA9RKtpIx_5EVcBojLzw6po",
          authDomain: "mental-health-monitering-app.firebaseapp.com",
          projectId: "mental-health-monitering-app",
          storageBucket: "mental-health-monitering-app.firebasestorage.app",
          messagingSenderId: "871402910145",
          appId: "1:871402910145:web:a3c5d0c01d7aece7cc7f40",
        );

      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }
}
