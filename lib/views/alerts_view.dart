import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

class AlertsView extends StatelessWidget {
  const AlertsView({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              const Text(
                'Peringatan & Notifikasi',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Sistem Peringatan Pintar',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 30),

              // Smart Alert Cards List
              _buildAlertCard(
                icon: LucideIcons.alertTriangle,
                title: 'BAHAYA',
                message: 'Indeks UV Ekstrem (8.5). Tindakan: Pasang pelindung tanaman segera.',
                colorMap: Colors.red,
              ),
              const SizedBox(height: 16),
              
              _buildAlertCard(
                icon: LucideIcons.cloudLightning,
                title: 'WASPADA',
                message: 'Kelembapan Udara Rendah (30%). Tindakan: Cek sistem irigasi otomatis.',
                colorMap: Colors.orange,
              ),
              const SizedBox(height: 16),
              
              _buildAlertCard(
                icon: LucideIcons.checkCircle,
                title: 'AMAN',
                message: 'Kualitas Udara Bagus. Kondisi aman untuk pemupukan luar ruangan.',
                colorMap: Colors.green,
              ),
              const SizedBox(height: 16),
              
              _buildAlertCard(
                icon: LucideIcons.info,
                title: 'INFO',
                message: 'Pembaruan Sistem: Pemeliharaan server dijadwalkan besok pukul 02:00 WIB.',
                colorMap: Colors.blue,
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAlertCard({
    required IconData icon,
    required String title,
    required String message,
    required MaterialColor colorMap,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colorMap.shade100, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: colorMap.withValues(alpha: 0.05),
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
              color: colorMap.shade50,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: colorMap.shade600, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                    color: colorMap.shade700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  message,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.black87,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
