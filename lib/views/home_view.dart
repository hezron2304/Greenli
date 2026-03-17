import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:shimmer/shimmer.dart';

import '../models/weather_model.dart';
import '../services/location_service.dart';
import '../services/weather_service.dart';
import '../services/auth_service.dart';
import '../services/ai_service.dart';
import 'analysis_view.dart';
import 'alerts_view.dart';
import 'scan_view.dart';
import 'settings_view.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final LocationService _locationService = LocationService();
  final WeatherService _weatherService = WeatherService();
  
  int _selectedIndex = 0;
  String _cityName = 'Memuat lokasi...'; 
  bool _isLoadingWeather = true;    
  bool _isApiActivating = false;
  bool _isSearchingAI = false;
  String? _aiInsightText;
  bool _isFromAI = false;
  String _errorMessage = '';
  
  WeatherModel? _weatherData;

  @override
  void initState() {
    super.initState();
    _fetchWeatherData();
  }

  Future<void> _fetchWeatherData() async {
    setState(() {
      _isLoadingWeather = true;
      _isApiActivating = false;
      _errorMessage = '';
    });

    try {
      Position position = await _locationService.getCurrentPosition();

      WeatherModel weather = await _weatherService.getWeather(
        position.latitude, 
        position.longitude,
      );

      if (mounted) {
        setState(() {
          _cityName = weather.cityName;
          _weatherData = weather;
          _isLoadingWeather = false;
        });
        _fetchAIInsight();
      }
      
    } catch (e) {
      if (mounted) {
        setState(() {
          _cityName = 'Gagal mengambil lokasi GPS';
          _isLoadingWeather = false;
          _errorMessage = e.toString();
          
          if (_errorMessage.contains('API_KEY_ERROR') || _errorMessage.contains('401')) {
             _isApiActivating = true;
          }
        });
      }
    }
  }

  Future<void> _fetchAIInsight() async {
    if (_weatherData == null) return;
    
    setState(() {
      _isSearchingAI = true;
    });

    final tipResult = await AiService().getAIInsight(
      _weatherData!.temp,
      _weatherData!.uvIndex,
      _weatherData!.humidity.toInt(),
    );

    if (mounted) {
      setState(() {
        _aiInsightText = tipResult.text;
        _isFromAI = tipResult.isAI;
        _isSearchingAI = false;
      });
    }
  }

  // 3. WEATHER CONDITION MAPPING: Map English to Indonesian manually just in case
  String translateCondition(String condition) {
    String lowerCond = condition.toLowerCase();
    
    if (lowerCond.contains('patchy rain')) return "Hujan ringan di sekitar";
    if (lowerCond.contains('sunny')) return "Cerah";
    if (lowerCond.contains('partly cloudy')) return "Cerah Berawan";
    if (lowerCond.contains('overcast')) return "Mendung";
    if (lowerCond.contains('cloudy')) return "Berawan";
    if (lowerCond.contains('clear')) return "Cerah";
    
    // Fallback if it's already translated natively by WeatherAPI due to &lang=id
    return condition;
  }

  // 2. AI INSIGHT: Translate EcoTip Logic to Indonesian
  String getEcoTip(WeatherModel? weather) {
    if (weather == null) return "Memuat data lahan...";
    
    if (weather.uvIndex > 6.0) {
      return "Indeks UV sangat tinggi. Lindungi tanaman muda dari sinar matahari langsung.";
    } else if (weather.pm25 > 50.0) {
      return "Kualitas udara memburuk. Gunakan masker saat beraktivitas di lahan.";
    } else {
      return "Kondisi lahan sangat ideal untuk bertani hari ini!";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA), 
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _buildDashboard(),
          const AnalysisView(), // Replaced index 1 with the AnalysisView
          const Center(child: Text('Halaman Pindai')),
          const AlertsView(),   // Replaced index 3 with the AlertsView
          const SettingsView(), // Index 4: Pengaturan (Settings)
        ],
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
      floatingActionButton: Transform.translate(
        offset: const Offset(0, -10), // Elevates the button 10 pixels higher
        child: SizedBox(
          height: 64, // Bigger button size for elegance
          width: 64,
          child: FloatingActionButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ScanView()),
              );
            },
            backgroundColor: Colors.green,
            elevation: 4,
            shape: const CircleBorder(),
            child: const Icon(LucideIcons.scan, color: Colors.white, size: 28),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

  // Extracted the old body into a local dashboard builder
  Widget _buildDashboard() {
    return SafeArea(
      child: RefreshIndicator(
        onRefresh: _fetchWeatherData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                const SizedBox(height: 30),
                _buildWeatherCard(),
                const SizedBox(height: 30),
                _buildSoilStatusHeader(),
                const SizedBox(height: 20),
                _buildSoilMetricsGrid(),
                const SizedBox(height: 30),
                _buildAIInsightSection(),
                const SizedBox(height: 40), 
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================
  // 1. Header Section
  // ==========================================
  Widget _buildHeader() {
    final _authService = AuthService(); // Local instance to use

    return FutureBuilder<Map<String, dynamic>?>(
      future: _authService.getUserData(),
      builder: (context, snapshot) {
        String formattedDate = DateFormat('dd MMMM yyyy', 'id_ID').format(DateTime.now());
        String firstName = '';
        String initial = 'G'; // Default

        if (snapshot.connectionState == ConnectionState.waiting) {
          // Keep empty for shimmer condition
        } else if (snapshot.hasData && snapshot.data != null) {
          firstName = snapshot.data!['firstName'] ?? '';
          if (firstName.isNotEmpty) {
            initial = firstName[0].toUpperCase();
          }
        } else {
          firstName = 'Petani'; // Fallback if no data or error
        }

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  formattedDate,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      _getGreeting() + ', ',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    if (snapshot.connectionState == ConnectionState.waiting)
                      Shimmer.fromColors(
                        baseColor: Colors.grey.shade300,
                        highlightColor: Colors.grey.shade100,
                        child: Container(
                          width: 80,
                          height: 24,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      )
                    else
                      Text(
                        firstName.isNotEmpty ? firstName : 'Petani',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                  ],
                ),
              ],
            ),
            
            // Dynamic Profile Icon with Initial
            Container(
              width: 45,
              height: 45,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF0D805F).withValues(alpha: 0.1),
                border: Border.all(color: Colors.green.withValues(alpha: 0.2)),
              ),
              child: Center(
                child: snapshot.connectionState == ConnectionState.waiting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF0D805F)),
                      )
                    : Text(
                        initial,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0D805F),
                        ),
                      ),
              ),
            ),
          ],
        );
      },
    );
  }

  // ==========================================
  // Helper: Get Dynamic Greeting Time
  // ==========================================
  String _getGreeting() {
    int hour = DateTime.now().hour;
    if (hour >= 5 && hour < 11) {
      return 'Selamat Pagi';
    } else if (hour >= 11 && hour < 15) {
      return 'Selamat Siang';
    } else if (hour >= 15 && hour < 18) {
      return 'Selamat Sore';
    } else {
      return 'Selamat Malam';
    }
  }

  // ==========================================
  // Helper: Get Weather Icon
  // ==========================================
  Widget _getWeatherIcon(String condition) {
    String lowerCondition = condition.toLowerCase();
    
    if (lowerCondition.contains('cerah berawan') || lowerCondition.contains('partly')) {
      return SizedBox(
        width: 80,
        height: 80,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // The Sun
            Positioned(
              top: 5,
              right: 15,
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const RadialGradient(
                    colors: [Color(0xFFFFE066), Color(0xFFFFB300)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.orange.withValues(alpha: 0.4),
                      blurRadius: 15,
                      spreadRadius: 2,
                    ),
                  ],
                ),
              ),
            ),
            // The Cloud Base
            Positioned(
              bottom: 10,
              left: 5,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // Cloud bumps
                  Positioned(
                    top: -12,
                    left: 15,
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.95),
                      ),
                    ),
                  ),
                  Positioned(
                    top: -8,
                    right: 15,
                    child: Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.95),
                      ),
                    ),
                  ),
                  // Base Pill
                  Container(
                    width: 70,
                    height: 36,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.95),
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    } else if (lowerCondition.contains('hujan') || lowerCondition.contains('rain')) {
      return const Icon(LucideIcons.cloudRain, color: Colors.white, size: 64);
    } else if (lowerCondition.contains('cerah') || lowerCondition.contains('clear')) {
      return const Icon(LucideIcons.sun, color: Colors.yellowAccent, size: 64);
    } else if (lowerCondition.contains('awan') || lowerCondition.contains('cloud')) {
      return const Icon(LucideIcons.cloud, color: Colors.white, size: 64);
    } else {
      return const Icon(LucideIcons.thermometerSun, color: Colors.white, size: 64);
    }
  }

  // ==========================================
  // 2. Weather Card Section
  // ==========================================
  Widget _buildWeatherCard() {
    if (_isLoadingWeather) {
      return Shimmer.fromColors(
        baseColor: Colors.grey.shade300,
        highlightColor: Colors.grey.shade100,
        child: Container(
          height: 160,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      );
    }

    if (_isApiActivating || _errorMessage.isNotEmpty && _weatherData == null) {
      return Container(
        height: 160,
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF52B144), Color(0xFF74C65A)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(LucideIcons.alertCircle, color: Colors.white, size: 32),
              const SizedBox(height: 8),
              Text(
                _isApiActivating 
                  ? "Menunggu Aktivasi API...\n(Coba lagi nanti)" 
                  : "Error:\n$_errorMessage\nTarik ke bawah untuk muat ulang.",
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
      );
    }

    String tempText = '${_weatherData!.temp.round()}°C';
    String conditionText = translateCondition(_weatherData!.description);

    return Container(
      padding: const EdgeInsets.all(20),
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF52B144), Color(0xFF74C65A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.green.withValues(alpha: 0.25),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(LucideIcons.mapPin, color: Colors.white70, size: 16),
                  const SizedBox(width: 6),
                  Text(
                    _cityName, 
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                tempText,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 38,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -1,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                conditionText.capitalize(),
                style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 14),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _getWeatherIcon(conditionText),
            ],
          )
        ],
      ),
    );
  }

  // ==========================================
  // 3. Soil Metrics Grid Section
  // ==========================================
  Widget _buildSoilStatusHeader() {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Kondisi Lahan & Cuaca',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        Text(
          'Laporan Detail',
          style: TextStyle(
            fontSize: 12,
            color: Colors.green,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildSoilMetricsGrid() {
    if (_isLoadingWeather) {
      return Shimmer.fromColors(
        baseColor: Colors.grey.shade300,
        highlightColor: Colors.grey.shade100,
        child: GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 1.25,
          crossAxisSpacing: 15,
          mainAxisSpacing: 15,
          children: List.generate(4, (index) => Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
          )),
        ),
      );
    }

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.25,
      crossAxisSpacing: 15,
      mainAxisSpacing: 15,
      children: [
        _buildMetricCard(
          icon: LucideIcons.droplets,
          title: 'KELEMBAPAN TANAH',
          value: '32%', 
          status: 'Rendah',
          statusColor: Colors.red,
          iconColor: Colors.blue,
        ),
        _buildMetricCard(
          icon: LucideIcons.cloud,
          title: 'KELEMBAPAN UDARA',
          value: '${_weatherData?.humidity.round() ?? 0}%',
          status: 'Uap Air',
          statusColor: Colors.green,
          iconColor: Colors.teal,
        ),
        _buildMetricCard(
          icon: LucideIcons.sunMedium,
          title: 'INDEKS UV',
          value: '${_weatherData?.uvIndex ?? 0}',
          status: 'Paparan Sinar',
          statusColor: Colors.orange,
          iconColor: Colors.orangeAccent,
        ),
        _buildMetricCard(
          icon: LucideIcons.wind,
          title: 'KUALITAS UDARA',
          value: '${_weatherData?.pm25 ?? 0}',
          status: 'Polusi',
          statusColor: Colors.purple,
          iconColor: Colors.purpleAccent,
        ),
      ],
    );
  }

  Widget _buildMetricCard({
    required IconData icon,
    required String title,
    required String value,
    required String status,
    required Color statusColor,
    required Color iconColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor, size: 16),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.black87,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            status,
            style: TextStyle(
              color: statusColor,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // 4. AI Insight Section
  // ==========================================
  Widget _buildAIInsightSection() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      decoration: BoxDecoration(
        color: const Color(0xFF1E211D), // Dark Bento Card
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _isFromAI ? LucideIcons.sparkles : LucideIcons.leaf, 
              color: _isFromAI ? Colors.amber : Colors.greenAccent, 
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      _isFromAI ? 'AI Insight' : 'Greenli Tip',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: _isFromAI ? Colors.amber.withValues(alpha: 0.2) : Colors.greenAccent.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          if (!_isFromAI) const Icon(LucideIcons.badgeCheck, color: Colors.greenAccent, size: 12),
                          if (!_isFromAI) const SizedBox(width: 4),
                          Text(
                            _isFromAI ? 'AI Gemini' : 'Greenli Engine',
                            style: TextStyle(
                              color: _isFromAI ? Colors.amber : Colors.greenAccent,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (_weatherData == null || _isLoadingWeather || _isSearchingAI)
                  Shimmer.fromColors(
                    baseColor: Colors.grey.shade700,
                    highlightColor: Colors.grey.shade500,
                    child: const Text(
                      "Sedang menganalisis...",
                      style: TextStyle(
                        fontStyle: FontStyle.italic,
                        color: Colors.white,
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                  )
                else
                  GestureDetector(
                    onTap: _fetchAIInsight,
                    child: Text(
                      _aiInsightText ?? "Gagal memuat saran, coba klik lagi ya.",
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // 5. Custom Bottom Navigation Bar
  // ==========================================
  Widget _buildBottomNavigationBar() {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      backgroundColor: Colors.white,
      selectedItemColor: Colors.green,
      unselectedItemColor: Colors.grey.shade400,
      selectedLabelStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
      unselectedLabelStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.normal),
      elevation: 10,
      currentIndex: _selectedIndex,
      onTap: (index) {
        setState(() {
          _selectedIndex = index;
        });
      },
      items: const [
        BottomNavigationBarItem(
          icon: Padding(padding: EdgeInsets.only(bottom: 4), child: Icon(LucideIcons.home)),
          label: 'Beranda',
        ),
        BottomNavigationBarItem(
          icon: Padding(padding: EdgeInsets.only(bottom: 4), child: Icon(LucideIcons.barChart2)),
          label: 'Analisis',
        ),
        // Empty space for FAB
        BottomNavigationBarItem(
          icon: Icon(Icons.camera, color: Colors.transparent), 
          label: 'Pindai',
        ),
        BottomNavigationBarItem(
          icon: Padding(padding: EdgeInsets.only(bottom: 4), child: Icon(LucideIcons.bell)),
          label: 'Peringatan',
        ),
        BottomNavigationBarItem(
          icon: Padding(padding: EdgeInsets.only(bottom: 4), child: Icon(LucideIcons.settings)),
          label: 'Pengaturan',
        ),
      ],
    );
  }
}

// Extension to capitalize text
extension StringExtension on String {
  String capitalize() {
    if (isEmpty) return "";
    return "${this[0].toUpperCase()}${substring(1)}";
  }
}
