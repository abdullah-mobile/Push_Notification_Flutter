import 'package:flutter/material.dart';

import 'notification_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  final notificationService = NotificationService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Firebase Notificatios"),
        centerTitle: true,
        backgroundColor: Colors.blue,
      ),
      body: Center(
        child: Column(
          children: [
            InkWell(
                onTap: () async {
                  final success = await notificationService.sendPushNotification(
                    deviceToken: 'cxO0Xt2nQCWI-aJuoUTZ-4:APA91bGv1fgQ1sWi4XeG0m00QsVGQVDwbwvl8YGM2hzN4ziHsWi6qV00GmXmnd7hLF1cy8ccA_siMZ-VpZlWAmArch9V1XfIYgsrgnWXoUVfuIgOEOojzq4',
                    title: 'The Notification',
                    body: 'The Body Of The Notification',
                  );
                },
                child: Text("Press Me To Send Push Notification")
            ),
            SizedBox(height: 20,),
            Text("Please Read README.md to setup notifications for your project."),
          ],
        ),
      ),
    );
  }
}
