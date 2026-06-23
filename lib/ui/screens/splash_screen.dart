import 'package:flutter/material.dart';
import '../../core/theme.dart';
import 'auth/login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToNext();
  }

  _navigateToNext() async {
    // Memberikan jeda 3 detik sebelum pindah halaman
    await Future.delayed(const Duration(seconds: 3));
    
    // Mengecek apakah widget masih aktif sebelum melakukan navigasi
    if (!mounted) return;

    // Pindah ke halaman Login dan hapus Splash Screen dari history (tidak bisa di-back)
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            // Bisa diganti dengan Image.asset('assets/logo.png') nanti
            Icon(
              Icons.engineering,
              size: 80,
              color: AppTheme.accentColor,
            ),
            SizedBox(height: 24),
            Text(
              'Engineering\nDashboard',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
                height: 1.2,
              ),
            ),
            SizedBox(height: 48),
            CircularProgressIndicator(
              color: AppTheme.accentColor,
            ),
          ],
        ),
      ),
    );
  }
}