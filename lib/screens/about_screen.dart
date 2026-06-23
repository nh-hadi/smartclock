import 'dart:ui';
import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF060B1A),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 100),
        child: Column(
          children: [
            // ─── BAGIAN LOGO IDS STORE ───────────────────────────────────────
            _buildLogoSection(),
            const SizedBox(height: 20),

            // ─── INFORMASI JAM PREMIUM ───────────────────────────────────────
            _buildInfoSection(),
            const SizedBox(height: 24),

            // ─── TIM PENGEMBANG ──────────────────────────────────────────────
            _buildTeamSection(),
            const SizedBox(height: 28),

            // ─── IKON SOSIAL MEDIA ───────────────────────────────────────────
            _buildSocialRow(),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  // ===================================================================
  // LOGO SECTION – Logo IDS Store + judul + badge
  // ===================================================================
  Widget _buildLogoSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      decoration: BoxDecoration(
        color: const Color(0xFF0D1530),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFF1E2D5A),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF00C6FF).withOpacity(0.07),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        children: [
          // Logo IDS Store (gambar dari assets)
          Container(
            width: 110,
            height: 110,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF00C6FF).withOpacity(0.3),
                  blurRadius: 18,
                  spreadRadius: 3,
                ),
              ],
            ),
            child: ClipOval(
              child: Padding(
                padding: const EdgeInsets.all(6.0),
                child: Image.asset(
                  'assets/logo_ids_store.png',
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.storefront, size: 60, color: Color(0xFF0D47A1)),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Judul
          const Text(
            'IDS STORE TECHNOLOGY',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: 1.5,
              shadows: [
                Shadow(
                  color: Color(0xFF00C6FF),
                  blurRadius: 10,
                ),
              ],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),

          // Badge "OFFICIAL ELECTRONIC & IOT STORE"
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFF00C6FF).withOpacity(0.6), width: 1),
              borderRadius: BorderRadius.circular(30),
              color: const Color(0xFF00C6FF).withOpacity(0.08),
            ),
            child: const Text(
              'OFFICIAL ELECTRONIC & IOT STORE',
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color: Color(0xFF8EC8F7),
                letterSpacing: 1.2,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ===================================================================
  // INFO SECTION – Tabel spesifikasi firmware
  // ===================================================================
  Widget _buildInfoSection() {
    final List<Map<String, String>> infoItems = [
      {'label': 'Nama Produk',         'value': 'IDS Clock Premium Pro'},
      {'label': 'Versi Firmware',      'value': 'v4.0.0'},
      {'label': 'Mikrokontroler',      'value': 'ESP8266 (NodeMCU/ESP-12F)'},
      {'label': 'Driver Animasi',      'value': 'WS2812FX Asynchronous (Dual-Bus)'},
      {'label': 'Urutan Driver',       'value': '30 LED Segmen (D5) & 7 LED Frame (D6)'},
      {'label': 'Suhu & Sinkronisasi', 'value': 'DS3231 RTC & NTP Internet Auto-Sync'},
    ];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF0D1530),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFF1E2D5A),
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header tabel
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Color(0xFF1E2D5A), width: 1),
              ),
            ),
            child: const Text(
              'INFORMASI JAM PREMIUM',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: Color(0xFF00C6FF),
                letterSpacing: 1.8,
              ),
            ),
          ),

          // Baris-baris informasi
          ...infoItems.asMap().entries.map((entry) {
            final isLast = entry.key == infoItems.length - 1;
            return _buildInfoRow(
              entry.value['label']!,
              entry.value['value']!,
              isLast: isLast,
            );
          }),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isLast = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(
                bottom: BorderSide(color: Color(0xFF131E3A), width: 1),
              ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Label kiri
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                color: Color(0xFF8298C0),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          // Nilai kanan
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 11,
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  // ===================================================================
  // TEAM SECTION – Avatar + nama + jabatan
  // ===================================================================
  Widget _buildTeamSection() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      decoration: BoxDecoration(
        color: const Color(0xFF0D1530),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFF1E2D5A),
          width: 1.2,
        ),
      ),
      child: Column(
        children: [
          // Label "TIM PENGEMBANG"
          const Text(
            'TIM PENGEMBANG',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: Color(0xFF00C6FF),
              letterSpacing: 1.8,
            ),
          ),
          const SizedBox(height: 20),

          // Avatar developer
          Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF9B59FF).withOpacity(0.4),
                  blurRadius: 18,
                  spreadRadius: 3,
                ),
              ],
            ),
            child: ClipOval(
              child: Padding(
                padding: const EdgeInsets.all(6.0),
                child: Image.asset(
                  'assets/logo_hadi_small.png',
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.person, size: 50, color: Color(0xFF9035FF)),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Nama
          const Text(
            'Hadi & Dzeky',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              shadows: [
                Shadow(
                  color: Color(0xFF9B59FF),
                  blurRadius: 8,
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),

          // Jabatan
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFF9035FF).withOpacity(0.12),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: const Color(0xFF9035FF).withOpacity(0.4),
                width: 1,
              ),
            ),
            child: const Text(
              'CREATIVE IOT ENGINEER',
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color: Color(0xFFBB86FF),
                letterSpacing: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ===================================================================
  // SOCIAL ROW – WhatsApp, Instagram, Globe
  // ===================================================================
  Widget _buildSocialRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildSocialIcon(
          icon: Icons.chat_bubble_rounded, // WhatsApp placeholder
          color: const Color(0xFF25D366),
          onTap: () {},
        ),
        const SizedBox(width: 20),
        _buildSocialIcon(
          icon: Icons.camera_alt_rounded, // Instagram placeholder
          color: const Color(0xFFE1306C),
          onTap: () {},
        ),
        const SizedBox(width: 20),
        _buildSocialIcon(
          icon: Icons.language_rounded, // Globe/Web
          color: const Color(0xFF00C6FF),
          onTap: () {},
        ),
      ],
    );
  }

  Widget _buildSocialIcon({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          shape: BoxShape.circle,
          border: Border.all(color: color.withOpacity(0.5), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.2),
              blurRadius: 12,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Icon(icon, color: color, size: 24),
      ),
    );
  }
}
