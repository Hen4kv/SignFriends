import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';

/// [MAIN ENTRY POINT]
/// Titik awal eksekusi program Flutter.
/// Menginisialisasi kelas SignFriendsApp sebagai widget akar (Root Widget).
void main() {
  runApp(const SignFriendsApp());
}

/// [ROOT WIDGET - SIGN FRIENDS APP]
/// Menentukan konfigurasi dasar aplikasi seperti tema, judul, dan layar awal (SplashScreen).
class SignFriendsApp extends StatelessWidget {
  const SignFriendsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Sign Friends',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      /// Menunjuk SplashScreen sebagai layar pertama yang dieksekusi setelah App ter-load
      home: const SplashScreen(),
    );
  }
}