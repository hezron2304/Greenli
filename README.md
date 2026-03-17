# 🌿 Greenli - Precision Agriculture Monitoring App

Greenli adalah solusi digital berbasis mobile untuk pemantauan kondisi mikroklimat lahan secara real-time. Aplikasi ini membantu petani memitigasi risiko cuaca ekstrem (seperti indeks UV tinggi) dengan memberikan saran berbasis AI (Gemini) secara cerdas.

---

## 🚀 Fitur Utama
* **Dashboard Real-time**: Monitoring suhu, kelembapan, indeks UV, dan kualitas udara.
* **Smart AI Insight**: Integrasi dengan Google Gemini AI untuk memberikan saran perawatan tanaman berdasarkan data sensor.
* **Fail-Safe Mechanism**: Sistem cadangan (fallback) dengan 100+ bank data saran lokal jika koneksi internet terputus.
* **Analisis Tren**: Grafik kesehatan lahan mingguan untuk evaluasi jangka panjang.

---

## 🛠️ Alat & Teknologi
* **Frontend**: [Flutter](https://flutter.dev/) (Framework Dart)
* **Backend**: [Firebase](https://firebase.google.com/) (Authentication & Firestore)
* **AI Engine**: Google Generative AI (Gemini Pro API)
* **Data Cuaca**: OpenWeatherMap / WeatherAPI
* **State Management**: Provider / SetState

---

## 📂 Struktur Proyek
Berikut adalah gambaran struktur folder utama dalam aplikasi Greenli:

```text
lib/
├── models/          # Model data (User, Weather, Insight)
├── services/        # Logika API (Gemini Service, Firebase, Location)
├── utils/           # Helper fungsi dan konstanta warna/tema
├── views/           # Halaman antarmuka (Home, Login, Analysis, Alerts)
├── widgets/         # Komponen UI yang dapat digunakan kembali
└── main.dart        # Titik masuk utama aplikasi

⚙️ Langkah Instalasi
1. Prasyarat
* Sudah menginstal Flutter SDK terbaru.
* Sudah menginstal Android Studio / VS Code dengan ekstensi Flutter.

2. Kloning Repositori
Bash
git clone [https://github.com/hezron2304/Greenli.git](https://github.com/hezron2304/Greenli.git)
cd Greenli

3. Instalasi Dependency
Bash
flutter pub get

🏃 Cara Menjalankan Aplikasi
Siapkan Emulator/Perangkat: Pastikan HP Android kamu sudah dalam mode Developer dan terhubung lewat kabel data atau gunakan emulator.

Konfigurasi API Key:
Buka file lib/services/ai_service.dart dan masukkan API Key Gemini kamu pada variabel _apikey.

Jalankan Project:

Bash
flutter run
Build APK (Untuk Rilis):
Jika ingin membuat file APK siap instal:

Bash
flutter build apk --split-per-abi
Hasil build akan tersedia di build/app/outputs/flutter-apk/Greenli_MobileApp_BuildApp_2026.apk.

Informasi Tim
Aisyah Nim 2413000146
Hezron Marito Sianipar Nim 2312000047

# greenli

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
