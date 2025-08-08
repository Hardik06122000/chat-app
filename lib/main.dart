import 'dart:developer';

import 'package:chat_app/app/core/constants/app_variable.dart';
import 'package:chat_app/app/core/preferences/shared_data.dart';
import 'package:chat_app/app/modules/admin/provider/admin_chat_provider.dart';
import 'package:chat_app/app/modules/admin/provider/admin_provider.dart';
import 'package:chat_app/app/modules/auth/provider/auth_provider.dart';
import 'package:chat_app/app/modules/splash/splash_screen.dart';
import 'package:chat_app/app/modules/super_admin/provider/super_admin_provider.dart';
import 'package:chat_app/app/modules/user/provider/chat_history_provider.dart';
import 'package:chat_app/app/modules/user/provider/chat_provider.dart';
import 'package:chat_app/app/modules/user/provider/group/group_provider.dart';
import 'package:chat_app/app/modules/user/provider/user_provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

void main() async {
  // HttpOverrides.global = MyHttpOverrides();
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  TokenStorage.deleteToken();
  TokenStorage.deleteRole();
  TokenStorage.deleteId();
  if (!await _requestPermissions()) {
    log("Camera or Mic permission denied.");
    return;
  }
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>(create: (_) => AuthProvider()),
        ChangeNotifierProvider<AdminProvider>(create: (_) => AdminProvider()),
        ChangeNotifierProvider<UserProvider>(create: (_) => UserProvider()),
        ChangeNotifierProvider<ChatProvider>(create: (_) => ChatProvider()),
        ChangeNotifierProvider<SuperAdminProvider>(
          create: (_) => SuperAdminProvider(),
        ),
        ChangeNotifierProvider<ChatHistoryProvider>(
          create: (_) => ChatHistoryProvider(),
        ),
        ChangeNotifierProvider<AdminChatHistoryProvider>(
          create: (_) => AdminChatHistoryProvider(),
        ),
        ChangeNotifierProvider<GroupProvider>(create: (_) => GroupProvider()),
      ],
      child: MyApp(),
    ),
  );
}

Future<bool> _requestPermissions() async {
  final cameraStatus = await Permission.camera.request();
  final micStatus = await Permission.microphone.request();
  return cameraStatus.isGranted && micStatus.isGranted;
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tic Tac Toy',
      scaffoldMessengerKey: rootScaffoldMessengerKey,
      theme: ThemeData(useMaterial3: true),
      debugShowCheckedModeBanner: false,
      home: const SplashScreen(),
    );
  }
}

// class MyHttpOverrides extends HttpOverrides {
//   @override
//   HttpClient createHttpClient(SecurityContext? context) {
//     final client = super.createHttpClient(context);

//     client.badCertificateCallback =
//         (X509Certificate cert, String host, int port) {
//           // 📍 This is a good location to add logs!
//           print("🔒 Certificate received for $host:$port");
//           print("    Subject: ${cert.subject}");
//           print("    Valid from: ${cert.startValidity}");
//           print("    Valid to  : ${cert.endValidity}");

//           // ⚠️ Always return false in production!
//           return true;
//         };

//     return client;
//   }
// }
