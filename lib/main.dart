import 'package:engineering_service/ui/screens/auth/login_screen.dart';
import 'package:flutter/material.dart';
import 'core/theme.dart';
import 'ui/screens/splash_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Engineering Dashboard',
      debugShowCheckedModeBanner: false, // Menghilangkan pita merah "DEBUG"
      theme: AppTheme.lightTheme, // Pakai tema yang udah kita buat di awal
      home: const SplashScreen(), // Menjadikan Splash Screen sebagai halaman pertama
    );
  }
}