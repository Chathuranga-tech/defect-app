import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform, TargetPlatform, kIsWeb;

class DefaultFirebaseOptions {
  static FirebaseOptions? get currentPlatform {
    if (kIsWeb) {
      return const FirebaseOptions(
        apiKey: "AIzaSyCZF3O452iCKiQIy4lDXzSo9BSHoTvPmKI",
        authDomain: "admin-defect.firebaseapp.com",
        projectId: "admin-defect",
        storageBucket: "admin-defect.firebasestorage.app",
        messagingSenderId: "650902788985",
        appId: "1:650902788985:web:441860d067611d63b0eda8",
      );
    }
    // On mobile/desktop, native config files are used (google-services.json / GoogleService-Info.plist)
    return null;
  }
}


