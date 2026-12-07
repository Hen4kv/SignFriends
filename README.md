# SignFriends — Real-Time Sign Language Recognition App

**SignFriends** adalah aplikasi mobile berbasis **Flutter** yang mengintegrasikan algoritma **Convolutional Neural Network (CNN)** untuk mendeteksi dan mengklasifikasikan gerakan bahasa isyarat secara *real-time* melalui kamera perangkat.

## Fitur Utama
* **Deteksi Bahasa Isyarat Real-Time:** Memanfaatkan kamera smartphone untuk menangkap gestur tangan dan menerjemahkannya ke dalam teks secara langsung.
* **Klasifikasi Berbasis Deep Learning (CNN):** Pemrosesan citra dan inferensi model dilakukan secara efisien untuk menjaga responsivitas aplikasi di perangkat mobile.
* **Antarmuka Responsif & Ramah Pengguna:** Dirancang dengan UI yang bersih untuk memudahkan komunikasi dua arah.

## Tech Stack
* **Framework & Bahasa:** Flutter, Dart
* **Machine Learning / Computer Vision:** Convolutional Neural Network (CNN), TensorFlow Lite (TFLite)
* **Platform:** Android

## Struktur Proyek
* `lib/` — Kode sumber utama aplikasi (UI, *state management*, dan logika integrasi kamera/model).
* `assets/` — Aset gambar, ikon, serta file model *machine learning* dan label kelas.
* `android/` — Konfigurasi *build* dan perizinan kamera untuk sistem operasi Android.
