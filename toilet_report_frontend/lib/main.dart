import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import 'app.dart';
import 'core/storage/local_storage.dart';

// Safe background message handler
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Catch FCM background messages safely
  debugPrint("Handling background messaging: ${message.messageId}");
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize SharedPreferences local caching
  await LocalStorage.instance.init();

  // Initialize Firebase push notification (fail-safe for local testing)
  try {
    // Note: This block will catch exceptions if GoogleServices configuration JSON is missing
    await Firebase.initializeApp();
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
    
    final messaging = FirebaseMessaging.instance;
    await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    
    final fcmToken = await messaging.getToken();
    debugPrint("FCM token initialized: $fcmToken");
  } catch (e) {
    debugPrint("Firebase/FCM not fully configured on local device: $e. Skipping push initialization.");
  }

  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}
