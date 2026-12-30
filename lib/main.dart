import 'package:flutter/material.dart';
import 'home.dart';
import 'colors.dart';
import 'login_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'WhatsApp',
      theme: ThemeData(
        primaryColor: AppColors.tealGreen,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.tealGreen,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: AppColors.lightGreen,
          foregroundColor: Colors.white,
        ),
      ),
      home: const LoginPage(),
    );
  }
}