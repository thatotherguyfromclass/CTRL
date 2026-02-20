// ignore_for_file: unused_import

import 'package:ctrl/firebase_options.dart';
import 'package:ctrl/screens/auth_screen.dart';
import 'package:ctrl/screens/splash_screen.dart';
import 'package:ctrl/utils/app_theme.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CTRL',
      theme: AppTheme.darkTheme,
      home: SplashScreen(),
    );
  }
}
