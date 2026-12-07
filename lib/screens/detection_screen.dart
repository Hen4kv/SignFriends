import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import '../services/tflite_service.dart';
import '../widgets/button_nav.dart';
import 'home_screen.dart';

/// [SCREEN DETEKSI - ANTARMUKA KAMERA & AI]
/// Kelas ini bertindak sebagai jembatan (controller) antara perangkat keras lensa kamera Smartphone
/// dengan mesin inferensi (TFLiteService). Mengelola status (state) pemrosesan gambar secara real-time.
class DetectionScreen extends StatefulWidget {
  const DetectionScreen({super.key});

  @override
  State<DetectionScreen> createState() => _DetectionScreenState();
}

class _DetectionScreenState extends State<DetectionScreen> {
  /// [STATE VARIABLES]
  /// _cameraController: Mengontrol lensa, resolusi, dan tangkapan frame.
  /// _tfliteService: Instansiasi otak AI CNN MobileNetV2.
  CameraController? _cameraController;
  final TFLiteService _tfliteService = TFLiteService();

  bool _isCameraInitialized = false;
  bool _isProcessing = false;

  /// [LIFECYCLE INITIALIZATION]
  /// Dipanggil pertama kali saat layar dibuka.
  /// Membangkitkan mesin AI terlebih dahulu, baru kemudian menyalakan perangkat keras kamera.
  @override
  void initState() {
    super.initState();
    _initializeAll();
  }

  Future<void> _initializeAll() async {
    try {
      await _tfliteService.init();
      await _initCamera();
    } catch (e) {
      debugPrint("ERROR DETEKSI: $e");
    }
  }

  /// [HARDWARE CONFIGURATION - CAMERA]
  /// Mencari kamera belakang (back lens) perangkat dan mengatur resolusi ke Medium.
  /// Resolusi dibatasi agar pemrosesan piksel oleh AI tidak membebani RAM (Memory Optimization).
  Future<void> _initCamera() async {
    final cameras = await availableCameras();
    if (cameras.isEmpty) {
      throw Exception("Kamera tidak ditemukan di perangkat ini");
    }

    final camera = cameras.firstWhere(
          (cam) => cam.lensDirection == CameraLensDirection.back,
      orElse: () => cameras.first,
    );

    _cameraController = CameraController(
      camera,
      ResolutionPreset.medium,
      enableAudio: false,
    );

    await _cameraController!.initialize();
    if (mounted) {
      setState(() {
        _isCameraInitialized = true;
      });
    }
  }

  /// [CORE LOGIC - IMAGE CAPTURE & PREDICTION]
  /// Menggunakan metode "Static Frame Capture" (memotret) alih-alih "Live Video Stream".
  /// Alasan Arsitektur: Mencegah Thermal Throttling (HP panas) dan Memory Leak karena
  /// mesin CNN tidak dipaksa mengeksekusi komputasi berat setiap milidetik.
  Future<void> _takePicture() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized || _isProcessing) {
      return;
    }

    // Mengunci tombol agar user tidak melakukan spam klik saat AI sedang berpikir
    setState(() {
      _isProcessing = true;
    });

    try {
      final XFile file = await _cameraController!.takePicture();
      // Mengirim path gambar ke Service AI untuk diekstraksi nilainya
      final result = await _tfliteService.predict(file.path);

      if (result.isNotEmpty && mounted) {
        _showResultSheet(true, result['label']);
      } else if (mounted) {
        _showResultSheet(false, '');
      }
    } catch (e) {
      if (mounted) {
        _showResultSheet(false, '');
      }
    } finally {
      // Membuka kunci tombol setelah proses inferensi selesai
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  /// [MODAL UI - PREDICTION RESULT]
  /// Menampilkan Bottom Sheet dinamis berdasarkan hasil kembalian (return value) dari TFLiteService.
  void _showResultSheet(bool isSuccess, String label) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isSuccess ? const Color(0xFFE8F5E9) : const Color(0xFFFFEBEE),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isSuccess ? Icons.check_circle_outline : Icons.error_outline,
                  color: isSuccess ? const Color(0xFF388E3C) : const Color(0xFFD32F2F),
                  size: 48,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                isSuccess ? label.toUpperCase() : 'TIDAK DIKENALI',
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: Colors.black87,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                isSuccess
                    ? 'Terjemahan berhasil! Terus berlatih gerakan ini agar semakin mahir.'
                    : 'Isyarat tidak jelas atau objek tidak dikenali. Silakan coba lagi.',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Colors.black54,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7A23E8),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    isSuccess ? 'Selesai' : 'Coba Lagi',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// [MEMORY MANAGEMENT]
  /// Membersihkan alokasi memori saat layar ditutup agar tidak terjadi Memory Leak.
  @override
  void dispose() {
    _cameraController?.dispose();
    _tfliteService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final boxWidth = screenWidth * 0.75;
    final boxHeight = boxWidth * (4 / 3);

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
              const SizedBox(height: 6),
              const GradientTitle(text: 'Sign Friends', fontSize: 34),
              const SizedBox(height: 8),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Column(
                    children: [
                      _instructionCard(),
                      const SizedBox(height: 14),
                      Expanded(child: _cameraCard(boxWidth, boxHeight)),
                      const SizedBox(height: 14),
                    ],
                  ),
                ),
              ),
              AppBottomNavBar(
                currentIndex: 1,
                backgroundGradient: const LinearGradient(
                  colors: [Color(0xFF3E95F8), Color(0xFF50C0F4)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                onHomeTap: () {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (_) => const HomeScreen()),
                  );
                },
                onTranslateTap: () {},
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _instructionCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 16,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tunjukkan Tanganmu!',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: Colors.black,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Posisikan tangan di dalam kotak dan tekan tombol potret memulai.',
            style: TextStyle(
              fontSize: 12,
              height: 1.4,
              color: Colors.black87,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  /// [MODULAR COMPONENT - LENS PREVIEW & BOUNDING BOX]
  /// Merender tangkapan lensa secara real-time yang ditumpuk (Stack) dengan kotak pemandu kuning.
  Widget _cameraCard(double boxWidth, double boxHeight) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 16,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFFFBF7F4),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFCBC4C4), width: 1),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: !_isCameraInitialized
                    ? const Center(
                  child: CircularProgressIndicator(),
                )
                    : Stack(
                  fit: StackFit.expand,
                  children: [
                    CameraPreview(_cameraController!),
                    Center(
                      child: Container(
                        width: boxWidth,
                        height: boxHeight,
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.yellowAccent, width: 3),
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          GestureDetector(
            onTap: _isProcessing ? null : _takePicture,
            child: Container(
              height: 64,
              width: 64,
              decoration: BoxDecoration(
                color: _isProcessing ? Colors.grey : const Color(0xFF3E95F8),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(
                _isProcessing ? Icons.hourglass_bottom : Icons.camera_alt,
                color: Colors.white,
                size: 32,
              ),
            ),
          ),
        ],
      ),
    );
  }
}