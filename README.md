# firebase_notification
Instructions Setup The Project
1. First of All create the bundle id on apple developer account
2. than create flutter project with same project id 
3. integrate firebase with firebase CLI
4. Enable Firebase Messaging from firebase console
5. Download Key.json file from firebase
6. create folder secrets and paste the key.json file in it.
7. than create the .env file and paste your firebase credentials in it.
8. also paste the path to your .env file
9. Add the .env file and secrets folder to the .gitignore file
10. Add the path to pubspec.yaml file under assets portion{- .env, - secrets/key.json}
11. than open your xcode and enable push notifications for your bundle id in capabilities portion
12. also enable background modes for your bundle id in capabilities portion
13. under background modes enable background fetch and remote notifications
14. on Apple developer account, in certificates,identifiers and profiles, go to keys and create a new key.
15. enable APNs service under this key, in configure select sandbox & production and team scopped All Topics.
16. than save, continue and register
17. download the key and keep tab opened
18. than upload this key in firebase console under cloud messaging ios app 
19. you will find your team id under membership details
20. Now you can copy the NotificatonService From this project and use it in your project.
21. Remember to add these packages in pubspec.yaml file.(
22. firebase_core:
    firebase_messaging:
    http:
    googleapis_auth:
    flutter_dotenv:
    flutter_local_notifications: ^19.4.2
23. );
24. Atlast Add these configs to info.plist file
25. <key>UIBackgroundModes</key>
    <array>
    <string>fetch</string>
    <string>remote-notification</string>
    </array>

    <key>FirebaseAppDelegateProxyEnabled</key>
    <false/>

    <key>NSUserTrackingUsageDescription</key>
    <string>This identifier will be used to deliver personalized notifications and improve your app experience.</string>

    <key>UIUserNotificationSettings</key>
    <true/>

    <key>NSCalendarsUsageDescription</key>
    <string>This app needs calendar access to schedule reminders.</string>

    <key>NSRemindersUsageDescription</key>
    <string>This app needs reminders access to schedule notifications.</string>

    <key>UNUserNotificationCenter</key>
    <true/>
26. Add this permission to AndroidManifist File under manifist tag.
27. <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
28. And All Set

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
