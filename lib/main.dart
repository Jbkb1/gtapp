import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // <-- Add this import
import 'screens/splash_screen.dart';
import 'screens/loginScreen.dart';
import 'screens/createAccount.dart';
import 'screens/HomePage.dart';
import 'screens/UserPreferences.dart';
import 'screens/ThemeScreen.dart'; // <-- Import where ThemeProvider is defined
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'screens/GroupDashboard.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/Dashboard.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: MyApp(),
    ),
  );
}

Future<void> _setupFCM() async {
  FirebaseMessaging messaging = FirebaseMessaging.instance;

  // Ask permission
  NotificationSettings settings = await messaging.requestPermission();
  if (settings.authorizationStatus == AuthorizationStatus.authorized) {
    // Save FCM token to Firestore
    final token = await messaging.getToken();
    final user = FirebaseAuth.instance.currentUser;
    if (user != null && token != null) {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
        'fcmToken': token,
      });
    }
  }

  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    if (message.notification != null) {
      print('🔔 Push Notification: ${message.notification!.title}');
    }
  });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'GroupThnk',
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.lightBlue,
              primary: Colors.lightBlue,
              secondary: Colors.lightBlueAccent,
              brightness: Brightness.light,
            ),
            scaffoldBackgroundColor: Colors.white,
            appBarTheme: AppBarTheme(
              backgroundColor: Colors.white,
              iconTheme: IconThemeData(color: Colors.lightBlue),
              titleTextStyle: TextStyle(color: Colors.lightBlue, fontWeight: FontWeight.bold, fontSize: 20),
            ),
            tabBarTheme: TabBarTheme(
              labelColor: Colors.lightBlue,
              unselectedLabelColor: Colors.grey,
              indicator: UnderlineTabIndicator(
                borderSide: BorderSide(color: Colors.lightBlue, width: 2),
              ),
              overlayColor: WidgetStatePropertyAll(Colors.lightBlueAccent.withOpacity(0.1)),
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.lightBlue,
                foregroundColor: Colors.white,
              ),
            ),
          ),
          darkTheme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.lightBlue,
              primary: Colors.lightBlue,
              secondary: Colors.lightBlueAccent,
              brightness: Brightness.dark,
            ),
            scaffoldBackgroundColor: Colors.black,
            appBarTheme: AppBarTheme(
              backgroundColor: Colors.black,
              iconTheme: IconThemeData(color: Colors.lightBlue),
              titleTextStyle: TextStyle(color: Colors.lightBlue, fontWeight: FontWeight.bold, fontSize: 20),
            ),
            tabBarTheme: TabBarTheme(
              labelColor: Colors.lightBlueAccent,
              unselectedLabelColor: Colors.grey,
              indicator: UnderlineTabIndicator(
                borderSide: BorderSide(color: Colors.lightBlueAccent, width: 2),
              ),
              overlayColor: WidgetStatePropertyAll(Colors.lightBlueAccent.withOpacity(0.1)),
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.lightBlue,
                foregroundColor: Colors.white,
              ),
            ),
          ),
          themeMode: themeProvider.themeMode,
          initialRoute: '/',
          routes: {
            '/': (context) => SplashScreen(),
            '/login': (context) => LoginScreen(),
            '/createAccount': (context) => CreateAccountScreen(),
            '/home': (context) => HomePage(),
            '/userPreferences': (context) => UserPreferencesScreen(),
          },
          onGenerateRoute: (settings) {
            if (settings.name == '/groupDashboard') {
              final groupId = settings.arguments as String;
              return MaterialPageRoute(
                builder: (context) => GroupDashboardScreen(groupId: groupId),
              );
            }
            return null;
          },
        );
      },
    );
  }
}

