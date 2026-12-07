import 'package:flutter/material.dart';
import 'dart:math';

import '../widgets/button_nav.dart';
import 'detection_screen.dart';

/// [HOME SCREEN - DASHBOARD UTAMA APLIKASI]
/// Layar pusat (hub) yang bertugas menampilkan antarmuka edukasi
/// serta menyediakan jalur navigasi (routing) menuju modul pendeteksi AI.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

/// [STATE MANAGEMENT - HOME SCREEN]
/// Mengelola siklus hidup (lifecycle) layar utama dan menangani
/// logika pengacakan data dinamis saat antarmuka pertama kali dimuat.
class _HomeScreenState extends State<HomeScreen> {

  /// [DATASET STATIS - EDUKASI TULI]
  /// Kumpulan memori lokal berisi fakta-fakta budaya dan bahasa isyarat.
  static const List<String> _funFacts = [
    'Terdapat lebih dari 300 bahasa isyarat yang berbeda di seluruh dunia, tidak ada satu bahasa isyarat universal.',
    'Di Indonesia, terdapat dua sistem bahasa isyarat yang umum digunakan, yaitu BISINDO dan SIBI.',
    'Bahasa isyarat memiliki tata bahasa (grammar) dan struktur kalimatnya sendiri yang berbeda dari bahasa lisan.',
    'Ekspresi wajah dan gerakan tubuh adalah bagian yang sangat penting dari tata bahasa dalam bahasa isyarat.',
    'Bayi dapat belajar bahasa isyarat lebih cepat daripada bahasa lisan karena kendali motorik tangan berkembang lebih dulu.',
    'Tuli dengan huruf "T" besar merujuk pada identitas budaya dan komunitas, bukan sekadar kondisi medis.',
    'American Sign Language (ASL) ternyata lebih mirip dengan Bahasa Isyarat Prancis (LSF) dibandingkan Bahasa Isyarat Inggris (BSL).',
    'Otak manusia memproses bahasa isyarat di area yang sama dengan tempat ia memproses bahasa lisan.',
    'Banyak nama dalam komunitas Tuli diberikan menggunakan "Name Sign", yaitu isyarat khusus yang menggambarkan ciri khas seseorang.',
    'Bahasa isyarat tidak mengeja setiap kata huruf demi huruf, melainkan memiliki satu isyarat utuh untuk satu kata atau konsep.'
  ];

  late final String _currentFact;

  /// [STATE INITIALIZATION]
  /// Fungsi bawaan Flutter yang dipanggil sesaat sebelum layar di-render.
  /// Bertugas mengeksekusi algoritma Random untuk memilih satu fakta acak.
  @override
  void initState() {
    super.initState();
    final random = Random();
    _currentFact = _funFacts[random.nextInt(_funFacts.length)];
  }

  void _goHome(BuildContext context) {}

  /// [ROUTING LOGIC - TRANSISI KE AI]
  /// Menangani perpindahan memori UI ke layar kamera (DetectionScreen).
  /// Menggunakan pushReplacement agar layar Home tidak menumpuk di latar belakang.
  void _goTranslate(BuildContext context) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const DetectionScreen()),
    );
  }

  /// [MAIN BUILDER]
  /// Merakit susunan hierarki visual menggunakan metode pemecahan komponen (Modular UI)
  /// agar proses render lebih ringan dan kode mudah dikelola (maintainable).
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFFDE8F3), Color(0xFFF7D3E8)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 10),
              const GradientTitle(text: 'Sign Friends', fontSize: 32),
              const SizedBox(height: 24),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Column(
                    children: [
                      _welcomeCard(context),
                      const SizedBox(height: 16),
                      _howToUseCard(),
                      const SizedBox(height: 16),
                      _etikaCard(),
                      const SizedBox(height: 16),
                      _funFactCard(),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 6),
              AppBottomNavBar(
                currentIndex: 0,
                backgroundGradient: const LinearGradient(
                  colors: [Color(0xFF5F39D4), Color(0xFF8A4DF1)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                onHomeTap: () => _goHome(context),
                onTranslateTap: () => _goTranslate(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// [MODULAR COMPONENT - WELCOME CARD]
  Widget _welcomeCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Halo!!',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'Sudah siap untuk mencoba aplikasi ini?',
            style: TextStyle(
              fontSize: 11,
              color: Colors.black87,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 40,
            child: ElevatedButton(
              onPressed: () => _goTranslate(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0D47A1),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'Terjemahkan',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// [MODULAR COMPONENT - INSTRUCTION CARD]
  Widget _howToUseCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.help_outline, color: Color(0xFF3E95F8), size: 20),
              SizedBox(width: 8),
              Text(
                'Cara Penggunaan',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: Colors.black,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _buildVerticalStep(Icons.camera_alt_outlined, '1. Buka Kamera'),
          const SizedBox(height: 8),
          _buildVerticalStep(Icons.back_hand_outlined, '2. Posisikan Isyarat di Kotak'),
          const SizedBox(height: 8),
          _buildVerticalStep(Icons.check_circle_outline, '3. Lihat Hasil Terjemahan'),
        ],
      ),
    );
  }

  /// [HELPER WIDGET - STEP BUILDER]
  Widget _buildVerticalStep(IconData icon, String title) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFFFBF7F4),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE0E0E0), width: 1),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFE0E0E0), width: 1),
            ),
            child: Icon(icon, color: const Color(0xFF0D47A1), size: 16),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// [MODULAR COMPONENT - ETHICS CARD]
  Widget _etikaCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.diversity_1, color: Color(0xFF9C27B0), size: 20),
              SizedBox(width: 8),
              Text(
                'Etika Berkomunikasi',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: Colors.black,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _buildEtikaItem(
            const Color(0xFFE3F2FD),
            const Color(0xFF1976D2),
            Icons.visibility_outlined,
            'Tatap Mata',
            'Jaga kontak mata saat berinteraksi.',
          ),
          const SizedBox(height: 6),
          _buildEtikaItem(
            const Color(0xFFFFF3E0),
            const Color(0xFFF57C00),
            Icons.touch_app_outlined,
            'Panggil Sopan',
            'Tepuk bahu perlahan untuk memanggil.',
          ),
          const SizedBox(height: 6),
          _buildEtikaItem(
            const Color(0xFFE8F5E9),
            const Color(0xFF388E3C),
            Icons.record_voice_over_outlined,
            'Artikulasi Jelas',
            'Bicara wajar dengan gerak bibir jelas.',
          ),
        ],
      ),
    );
  }

  /// [HELPER WIDGET - ETHICS ITEM BUILDER]
  Widget _buildEtikaItem(Color bgColor, Color iconColor, IconData icon, String title, String subtitle) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: iconColor.withOpacity(0.3), width: 1),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: iconColor.withOpacity(0.3), width: 1),
            ),
            child: Icon(icon, color: iconColor, size: 16),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: iconColor.withOpacity(0.9),
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// [MODULAR COMPONENT - FUN FACT CARD]
  Widget _funFactCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.lightbulb_outline, color: Color(0xFFFFB11F), size: 20),
              SizedBox(width: 8),
              Text(
                'Tahukah Kamu?',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: Colors.black,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFBF7F4),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFE0E0E0), width: 1),
            ),
            child: Text(
              _currentFact,
              style: const TextStyle(
                fontSize: 11,
                height: 1.4,
                color: Colors.black87,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.justify,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}