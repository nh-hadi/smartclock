import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';

class HeaderPillWidget extends StatefulWidget {
  final bool terhubung;
  final Map<String, dynamic> statusData;

  const HeaderPillWidget({
    super.key,
    required this.terhubung,
    required this.statusData,
  });

  @override
  State<HeaderPillWidget> createState() => _HeaderPillWidgetState();
}

class _HeaderPillWidgetState extends State<HeaderPillWidget> {
  String _waktuLokal = '-- : -- : --';
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          if (widget.terhubung && widget.statusData['jam'] != null) {
            _waktuLokal = widget.statusData['jam'];
          } else {
            final sekarang = DateTime.now();
            _waktuLokal =
                '${sekarang.hour.toString().padLeft(2, '0')} : '
                '${sekarang.minute.toString().padLeft(2, '0')} : '
                '${sekarang.second.toString().padLeft(2, '0')}';
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Parsing suhu
    String suhuStr = '--.-';
    if (widget.statusData['suhu'] != null) {
      suhuStr = widget.statusData['suhu'].toString();
    } else if (widget.statusData['rtc_temp'] != null) {
      suhuStr = widget.statusData['rtc_temp'].toString();
    }

    final String namaWifi = widget.statusData['ssid'] ?? 'Namun...';
    final bool terhubung = widget.terhubung;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // ─── PILL HEADER – Glassmorphism Blur ─────────────────────
        Container(
          margin: const EdgeInsets.fromLTRB(12, 6, 12, 0),
          height: 48.0,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30.0),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF5B2FCC).withValues(alpha: 0.35),
                blurRadius: 20,
                spreadRadius: 2,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(30.0),
            child: BackdropFilter(
              // Efek blur frosted glass – mengaburkan konten di belakang pill
              filter: ImageFilter.blur(sigmaX: 20.0, sigmaY: 20.0),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30.0),
                  // Latar semi-transparan agar efek blur konten di belakang terlihat
                  color: const Color(0xFF0E0C1E).withValues(alpha: 0.50),
                  border: Border.all(
                    color: const Color(0xFF7B6FDD).withValues(alpha: 0.30),
                    width: 1.2,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // ── KIRI: IDS TECH + PREMIUM PRO + divider
                      Row(
                        children: [
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text(
                                'IDS TECH',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                  letterSpacing: 1.2,
                                ),
                              ),
                              Text(
                                'PREMIUM PRO',
                                style: TextStyle(
                                  fontSize: 6.5,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFFAA95FF),
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(width: 10),
                          Container(
                            height: 20,
                            width: 1,
                            color: const Color(0xFF4B40A0).withValues(alpha: 0.7),
                          ),
                          const SizedBox(width: 10),
                        ],
                      ),

                      // ── TENGAH: WAKTU DINAMIS
                      Expanded(
                        child: Center(
                          child: Text(
                            _waktuLokal,
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ),
                      ),

                      // ── KANAN: NAMA WIFI + IKON + SUHU
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            height: 20,
                            width: 1,
                            color: const Color(0xFF4B40A0).withValues(alpha: 0.7),
                          ),
                          const SizedBox(width: 10),
                          // Nama WiFi / status
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 68),
                            child: Text(
                              terhubung ? namaWifi : 'Namun...',
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w600,
                                color: terhubung
                                    ? const Color(0xFFAA95FF)
                                    : Colors.white54,
                                letterSpacing: 0.4,
                              ),
                            ),
                          ),
                          const SizedBox(width: 7),
                          // Ikon WiFi
                          Icon(
                            terhubung
                                ? Icons.wifi_rounded
                                : Icons.wifi_off_rounded,
                            size: 17,
                            color: terhubung
                                ? const Color(0xFF00E5FF)
                                : Colors.white30,
                          ),
                          const SizedBox(width: 7),
                          // Badge suhu
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFF00E5FF)
                                  .withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: const Color(0xFF00E5FF)
                                    .withValues(alpha: 0.35),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.thermostat,
                                  size: 9,
                                  color: Color(0xFF00E5FF),
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  '$suhuStr°',
                                  style: const TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF00E5FF),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),

        // ─── GARIS PELANGI (rainbow accent bar) ────────────────────
        Container(
          margin: const EdgeInsets.fromLTRB(12, 3, 12, 0),
          height: 3,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(3),
            gradient: const LinearGradient(
              colors: [
                Color(0xFFFF0080), // pink
                Color(0xFFFF5500), // oranye
                Color(0xFFFFDD00), // kuning
                Color(0xFF00C200), // hijau
                Color(0xFF00C8FF), // cyan
                Color(0xFF7C3FFF), // ungu
              ],
            ),
          ),
        ),
      ],
    );
  }
}
