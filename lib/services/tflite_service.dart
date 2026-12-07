import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

/// [SERVICE AI - ARSITEKTUR UTAMA COMPUTER VISION]
/// Kelas ini mengimplementasikan algoritma Convolutional Neural Network (CNN)
/// dengan meta-arsitektur Single Shot MultiBox Detector (SSD) dan backbone MobileNetV2.
/// Bertanggung jawab penuh atas pemrosesan gambar (Image Processing) hingga Inferensi (Inference).
class TFLiteService {
  Interpreter? _interpreter;
  List<String> _labels = [];

  /// [INISIALISASI MODEL EKTRAKSI]
  /// Memuat file .tflite ke dalam memori sebagai mesin inferensi utama
  /// dan memuat daftar kelas (labels) yang dikenali oleh model.
  Future<void> init() async {
    _interpreter = await Interpreter.fromAsset('assets/models/model_bahasa_isyarat.tflite');
    final labelData = await rootBundle.loadString('assets/labels/labels.txt');
    _labels = labelData.split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
  }

  /// [FUNGSI PREDIKSI - ALUR KERJA CNN]
  Future<Map<String, dynamic>> predict(String imagePath) async {
    if (_interpreter == null || _labels.isEmpty) return {};

    final bytes = await File(imagePath).readAsBytes();
    var image = img.decodeImage(bytes);
    if (image == null) return {};

    if (image.width > image.height) {
      image = img.copyRotate(image, angle: 90);
    }

    /// [1. MOBILENETV2 DYNAMIC INPUT RESOLUTION]
    /// MobileNetV2 membutuhkan ukuran input yang spesifik (misal: 256x256 atau 320x320).
    /// Blok ini membaca struktur (shape) dari layer pertama CNN secara dinamis.
    final inputTensor = _interpreter!.getInputTensor(0);
    final inputHeight = inputTensor.shape[1];
    final inputWidth = inputTensor.shape[2];

    int cropWidth = (image.width * 0.75).toInt();
    int cropHeight = (cropWidth * 4 / 3).toInt();

    if (cropHeight > image.height) {
      cropHeight = image.height;
      cropWidth = (cropHeight * 3 / 4).toInt();
    }

    final offsetX = (image.width - cropWidth) ~/ 2;
    final offsetY = (image.height - cropHeight) ~/ 2;

    /// [2. PRE-PROCESSING: CROPPING & RESIZING]
    /// Memotong gambar sesuai dengan area Bounding Box kuning di UI,
    /// lalu mengubah ukurannya agar sesuai dengan Tensor Input MobileNetV2.
    final croppedImage = img.copyCrop(
      image,
      x: offsetX,
      y: offsetY,
      width: cropWidth,
      height: cropHeight,
    );

    final resizedImage = img.copyResize(croppedImage, width: inputWidth, height: inputHeight);

    /// [3. NORMALIZATION (FLOAT32 CONVERSION)]
    /// Mengubah nilai piksel matriks gambar dari format RGB (0 - 255)
    /// menjadi format desimal Float32 (-1.0 hingga 1.0).
    /// Normalisasi ini sangat krusial agar fungsi aktivasi CNN bekerja optimal.
    final inputBuffer = Float32List(1 * inputHeight * inputWidth * 3);
    int pixelIndex = 0;
    for (int y = 0; y < inputHeight; y++) {
      for (int x = 0; x < inputWidth; x++) {
        final pixel = resizedImage.getPixel(x, y);
        inputBuffer[pixelIndex++] = (pixel.r / 127.5) - 1.0;
        inputBuffer[pixelIndex++] = (pixel.g / 127.5) - 1.0;
        inputBuffer[pixelIndex++] = (pixel.b / 127.5) - 1.0;
      }
    }

    final input = inputBuffer.buffer.asFloat32List().reshape([1, inputHeight, inputWidth, 3]);

    final outputTensors = _interpreter!.getOutputTensors();
    Map<int, Object> outputs = {};

    for (int i = 0; i < outputTensors.length; i++) {
      outputs[i] = List.filled(outputTensors[i].numElements(), 0.0).reshape(outputTensors[i].shape);
    }

    /// [4. INFERENCE: FORWARD PASS CNN]
    /// Titik di mana gambar dimasukkan ke dalam arsitektur Jaringan Saraf Tiruan.
    /// Model akan mengekstraksi fitur pola (Feature Extraction) menggunakan MobileNetV2.
    _interpreter!.runForMultipleInputs([input], outputs);

    double maxScore = 0.0;
    int maxIndex = -1;

    /// [5. POST-PROCESSING: SSD OUTPUT EXTRACTION]
    /// Single Shot Detector (SSD) mengeluarkan ribuan prediksi sekaligus.
    /// Logika perulangan (looping) ini bertugas memilah (Filtering) output dari laci tensor
    /// untuk mencari satu kelas klasifikasi dengan Confidence Score paling mutlak (tertinggi).
    var scoresArray = (outputs[1] as List)[0] as List;
    int offset = scoresArray[0].length - _labels.length;

    for (int i = 0; i < scoresArray.length; i++) {
      var anchorScores = scoresArray[i] as List;
      for (int c = offset; c < anchorScores.length; c++) {
        double score = (anchorScores[c] as num).toDouble();
        if (score > maxScore) {
          maxScore = score;
          maxIndex = c - offset;
        }
      }
    }

    /// [6. CONFIDENCE THRESHOLDING]
    /// Menyaring hasil. Jika skor akurasi (Confidence) di bawah 0.5 (50%),
    /// maka model akan menganggap objek tidak dikenali (Mengembalikan nilai kosong).
    if (maxIndex != -1 && maxIndex < _labels.length && maxScore >= 0.5) {
      return {
        'label': _labels[maxIndex],
        'confidence': maxScore,
      };
    }

    return {};
  }

  /// [MEMORY DISPOSAL]
  /// Menutup jalur inferensi saat tidak digunakan untuk mencegah kebocoran RAM (Memory Leak).
  void dispose() {
    _interpreter?.close();
  }
}