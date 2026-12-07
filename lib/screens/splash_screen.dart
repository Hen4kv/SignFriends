import 'dart:async';
import 'package:flutter/material.dart';
import 'home_screen.dart';

/// [SPLASH SCREEN - ENTRY POINT APLIKASI]
/// Layar antarmuka pertama yang dimuat oleh memori saat aplikasi dijalankan.
/// Berfungsi sebagai transisi visual (loading state) sebelum me-render Home Screen.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    /// [ROUTING & INITIALIZATION DELAY]
    /// Memberikan jeda asinkron (3 detik) agar sistem memiliki waktu bernapas
    /// sebelum memutus tumpukan layar (pushReplacement) dan pindah ke menu utama.
    Timer(const Duration(seconds: 3), () {
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const HomeScreen(),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF5F4BDB),
              Color(0xFF7B61FF),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const Spacer(),
              Image.asset(
                'assets/images/logo.png',
                width: 150,
              ),
              const SizedBox(height: 20),
              const Text(
                "Sign Friends",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  strokeWidth: 2.5,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                "© 2026 Kevin • TIF '22",
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}