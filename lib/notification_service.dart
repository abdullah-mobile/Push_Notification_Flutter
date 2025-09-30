import 'dart:convert';
import 'dart:developer';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:googleapis_auth/auth_io.dart';
import 'package:http/http.dart' as http;

class NotificationService {
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  Future<void> initFCM() async {
    try {
      // 1. Request permission
      NotificationSettings settings = await _firebaseMessaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        print("✅ Notifications permission granted");

        // 2. Get APNS token (iOS only)
        String? apnsToken = await _firebaseMessaging.getAPNSToken();
        print("📱 APNS Token: $apnsToken");

        // 3. Get FCM token
        String? fcmToken = await _firebaseMessaging.getToken();
        print("🔥 FCM Token: $fcmToken");
      } else {
        print("❌ Notifications permission denied");
      }

      // 4. Foreground message handler
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        print('📩 Foreground message received');
        if (message.notification != null) {
          print("Title: ${message.notification!.title}");
          print("Body: ${message.notification!.body}");
        }

        /// Foreground Local Notification
        RemoteNotification? notification = message.notification;
        AndroidNotification? android = message.notification?.android;
        if(notification != null && android != null){
          flutterLocalNotificationsPlugin.show(
            notification.hashCode,
            notification.title,
            notification.body,
            NotificationDetails(
              android: AndroidNotificationDetails(
                'high_importance_channel',
                'High Importance Notifications',
                channelDescription: 'Used for high importance notifications',
                importance: Importance.high,
                priority: Priority.high,
                ticker: 'ticker',
                icon: '@mipmap/ic_launcher',
              ),
              iOS: DarwinNotificationDetails(),
            ),
          );
        }
      });

      // 5. Background Notification Handler
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        print('📩 App opened from background');
        if (message.notification != null) {
          print("Title: ${message.notification!.title}");
          print("Body: ${message.notification!.body}");
        }
      });

      const AndroidInitializationSettings initializationSettingsAndroid = AndroidInitializationSettings('@mipmap/ic_launcher');
      const DarwinInitializationSettings initializationSettingsDarwin = DarwinInitializationSettings();
      const InitializationSettings initializationSettings = InitializationSettings(
          android: initializationSettingsAndroid,
          iOS: initializationSettingsDarwin,
      );

      await flutterLocalNotificationsPlugin.initialize(
          initializationSettings,
          onDidReceiveNotificationResponse: onDidReceiveNotificationResponse,
          onDidReceiveBackgroundNotificationResponse: onDidReceiveBackgroundNotificationResponse,
      );

      await createLocalNotificationChannel();

    } catch (e) {
      print("⚠️ Error initializing FCM: $e");
    }
  }

  /// Create Local Notification Channel
  Future<void>createLocalNotificationChannel() async {
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'high_importance_channel',
      'High Importance Notifications',
      importance: Importance.high,
    );

    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);

  }

  Future<AccessCredentials> _getAccessToken() async {
    final serviceAccountPath = dotenv.env['PATH_TO_SECRET'];

    String serviceAccountJson = await rootBundle.loadString(
      serviceAccountPath!,
    );

    // log("json: $serviceAccountJson");
    final serviceAccount = ServiceAccountCredentials.fromJson(
      serviceAccountJson,
    );

    final scopes = ['https://www.googleapis.com/auth/firebase.messaging'];

    final client = await clientViaServiceAccount(serviceAccount, scopes);
    return client.credentials;
  }

  Future<bool> sendPushNotification({
    required String deviceToken,
    required String title,
    required String body,
    Map<String, dynamic>? data,
  }) async {
    if (deviceToken.isEmpty) return false;

    final credentials = await _getAccessToken();
    final accessToken = credentials.accessToken.data;
    final projectId = dotenv.env['PROJECT_ID'];

    log("accessToken: $dotenv.env['PROJECT_ID']");

    final url = Uri.parse(
      'https://fcm.googleapis.com/v1/projects/$projectId/messages:send',
    );

    final message = {
      'message': {
        'token': deviceToken,
        'notification': {'title': title, 'body': body},
        'data': data ?? {},
      },
    };

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
      },
      body: jsonEncode(message),
    );

    if (response.statusCode == 200) {
      print('Notification sent successfully.');
      return true;
    } else {
      print('Failed to send notification: ${response.body}');
      return false;
    }
  }

}

onDidReceiveNotificationResponse(NotificationResponse details) {
  print("onDidReceiveNotificationResponse: $details");
}
onDidReceiveBackgroundNotificationResponse(NotificationResponse details) {
  print("onDidReceiveBackgroundNotificationResponse: $details");
}
