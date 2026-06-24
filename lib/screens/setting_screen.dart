import 'package:flutter/material.dart';
import '../services/esp_api_service.dart';
import '../services/esp_websocket_service.dart';
import 'package:app_settings/app_settings.dart';

class SettingScreen extends StatefulWidget {
  final EspApiService apiService;
  final EspWebsocketService websocketService;
  final Function(String) onIpSaved;

  const SettingScreen({
    super.key,
    required this.apiService,
    required this.websocketService,
    required this.onIpSaved,
  });

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  Map<String, dynamic> _statusData = {};
  bool _memuatWifi = false;
  List<dynamic> _jaringanWifi = [];

  // Boolean expand/collapse menu
  bool _expandRtc = false;
  bool _expandRotasi = false;
  bool _expandWifi = false;
  bool _expandSistem = false;

  // Form Kredensial WiFi
  final TextEditingController _apSsidController = TextEditingController();
  final TextEditingController _apPassController = TextEditingController();
  final TextEditingController _staSsidController = TextEditingController();
  final TextEditingController _staPassController = TextEditingController();

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _apSsidController.dispose();
    _apPassController.dispose();
    _staSsidController.dispose();
    _staPassController.dispose();
    super.dispose();
  }

  // Konfigurasi Tampilan (Rotasi) lokal
  bool _showTime = true;
  int _timeDur = 10;
  bool _showDate = false;
  int _dateDur = 3;
  bool _showYear = false;
  int _yearDur = 3;
  bool _showTemp = false;
  int _tempDur = 3;
  bool _h24 = true;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Map<String, dynamic>>(
      stream: widget.websocketService.statusStream,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          _statusData = snapshot.data!;
          _showTime = _statusData['show_time'] ?? _showTime;
          _timeDur = _statusData['time_dur'] ?? _timeDur;
          _showDate = _statusData['show_date'] ?? _showDate;
          _dateDur = _statusData['date_dur'] ?? _dateDur;
          _showYear = _statusData['show_year'] ?? _showYear;
          _yearDur = _statusData['year_dur'] ?? _yearDur;
          _showTemp = _statusData['show_temp'] ?? _showTemp;
          _tempDur = _statusData['temp_dur'] ?? _tempDur;
          _h24 = _statusData['h24'] ?? _h24;
        }

        final terhubung = widget.websocketService.apakahTerhubung;

        // Parsing data telemetri
        final rssi = _statusData['rssi'] ?? 0;
        final internet = _statusData['internet'] ?? false;
        final ip = _statusData['ip'] ?? (terhubung ? widget.websocketService.ipAddress : '0.0.0.0');
        final ssid = _statusData['ssid'] ?? '-';
        final heap = _statusData['heap'] != null ? '${(_statusData['heap'] / 1024).toStringAsFixed(0)} KB' : '0 KB';
        final ntpStatus = _statusData['ntp_status'] ?? 'WAITING';
        final uptimeDetik = _statusData['uptime'] ?? 0;
        final uptime = _formatUptime(uptimeDetik);
        
        // Parsing suhu
        String suhu = '--.-°C';
        if (_statusData['suhu'] != null) {
          suhu = '${_statusData['suhu']}°C';
        } else if (_statusData['rtc_temp'] != null) {
          suhu = '${_statusData['rtc_temp']}°C';
        }

        return Scaffold(
          backgroundColor: const Color(0xFF080616),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16.0, 12.0, 16.0, 110.0),
            children: [
              // -------------------------------------------------------------
              // KONEKSI IP ESP (Terhubung / Tidak)
              // -------------------------------------------------------------
              _buildKoneksiEsp(terhubung),
              const SizedBox(height: 16),

              // -------------------------------------------------------------
              // JUDUL PANEL TELEMETRI
              // -------------------------------------------------------------
              const Text(
                'TELEMETRI & STATUS SISTEM',
                style: TextStyle(
                  fontSize: 12.0,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF00E5FF), // Cyan Neon
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 12),
              GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 3.2, // lebih compact, tidak terlalu tinggi
                children: [
                  // 1. WiFi Signal
                  _buildCardTelemetri(
                    label: 'WiFi Signal',
                    nilai: rssi != 0 ? '$rssi dBm' : '- dBm',
                    extraWidget: _buildSignalIndicator(rssi),
                  ),
                  // 2. Internet Status
                  _buildCardTelemetri(
                    label: 'Internet Status',
                    nilai: internet ? 'ONLINE' : 'OFFLINE',
                    warnaNilai: internet ? const Color(0xFF00E5FF) : const Color(0xFFFF3B30),
                  ),
                  // 3. Nama Host
                  _buildCardTelemetri(
                    label: 'Nama Host',
                    nilai: 'jam-digital.local',
                  ),
                  // 4. Terhubung Ke
                  _buildCardTelemetri(
                    label: 'Terhubung Ke',
                    nilai: ssid,
                  ),
                  // 5. Free memory
                  _buildCardTelemetri(
                    label: 'Free memory (RAM)',
                    nilai: heap,
                  ),
                  // 6. NTP Sync
                  _buildCardTelemetri(
                    label: 'NTP Sync',
                    nilai: '',
                    extraWidget: _buildNtpBadge(ntpStatus),
                  ),
                  // 7. RTC Suhu
                  _buildCardTelemetri(
                    label: 'RTC Suhu',
                    nilai: suhu,
                  ),
                  // 8. Uptime
                  _buildCardTelemetri(
                    label: 'Uptime',
                    nilai: uptime,
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // -------------------------------------------------------------
              // MENU LIST CAPSULE (PENGATURAN WAKTU (RTC))
              // -------------------------------------------------------------
              _buildMenuCapsule(
                label: 'PENGATURAN WAKTU (RTC)',
                emoji: '⏰',
                isOpen: _expandRtc,
                onTap: () {
                  setState(() {
                    _expandRtc = !_expandRtc;
                  });
                },
              ),
              if (_expandRtc) ...[
                const SizedBox(height: 8),
                _buildRtcSettings(terhubung),
              ],
              const SizedBox(height: 12),

              // -------------------------------------------------------------
              // MENU LIST CAPSULE (ROTASI TAMPILAN JAM)
              // -------------------------------------------------------------
              _buildMenuCapsule(
                label: 'ROTASI TAMPILAN JAM',
                emoji: '🔄',
                isOpen: _expandRotasi,
                onTap: () {
                  setState(() {
                    _expandRotasi = !_expandRotasi;
                  });
                },
              ),
              if (_expandRotasi) ...[
                const SizedBox(height: 8),
                _buildRotasiSettings(terhubung),
              ],
              const SizedBox(height: 12),

              // -------------------------------------------------------------
              // MENU LIST CAPSULE (KONFIGURASI WI-FI)
              // -------------------------------------------------------------
              _buildMenuCapsule(
                label: 'KONFIGURASI WI-FI',
                emoji: '📶',
                isOpen: _expandWifi,
                onTap: () {
                  setState(() {
                    _expandWifi = !_expandWifi;
                  });
                },
              ),
              if (_expandWifi) ...[
                const SizedBox(height: 8),
                _buildWifiSettings(terhubung),
              ],
              const SizedBox(height: 12),

              // -------------------------------------------------------------
              // MENU LIST CAPSULE (PENGATURAN SISTEM)
              // -------------------------------------------------------------
              _buildMenuCapsule(
                label: 'PENGATURAN SISTEM',
                emoji: '⚙️',
                isOpen: _expandSistem,
                onTap: () {
                  setState(() {
                    _expandSistem = !_expandSistem;
                  });
                },
              ),
              if (_expandSistem) ...[
                const SizedBox(height: 8),
                _buildSistemSettings(terhubung),
              ],
              const SizedBox(height: 32),
            ],
          ),
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // HELPER WIDGETS
  // ---------------------------------------------------------------------------

  // ── KONEKSI ESP: Status Terhubung + Tombol Hubungkan (ke Setelan Wifi) ───────
  Widget _buildKoneksiEsp(bool terhubung) {
    final ssid = _statusData['ssid'] ?? '-';

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: const Color(0xFF151233),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: terhubung
              ? const Color(0xFF00E5FF).withOpacity(0.5)
              : Colors.redAccent.withOpacity(0.4),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: terhubung
                ? const Color(0xFF00E5FF).withOpacity(0.12)
                : Colors.redAccent.withOpacity(0.08),
            blurRadius: 18,
            spreadRadius: 2,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Lampu Status Bulat Berpendar
          Container(
            width: 8, height: 8,
            decoration: BoxDecoration(
              color: terhubung ? const Color(0xFF00E5FF) : Colors.redAccent,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: terhubung
                      ? const Color(0xFF00E5FF).withOpacity(0.6)
                      : Colors.redAccent.withOpacity(0.6),
                  blurRadius: 6, spreadRadius: 1,
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          // Label Status Terhubung / Tidak Terhubung
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  terhubung ? 'TERHUBUNG KE JAM' : 'TIDAK TERHUBUNG',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: terhubung ? const Color(0xFF00E5FF) : Colors.redAccent,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  terhubung ? 'Wi-Fi: $ssid' : 'Sambungkan HP ke Wi-Fi jam digital',
                  style: const TextStyle(
                    fontSize: 10, 
                    color: Color(0xFF8E9BB4),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          // Tombol Hubungkan (Jika tidak terhubung)
          if (!terhubung) ...[
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: () {
                try {
                  AppSettings.openAppSettings(type: AppSettingsType.wifi);
                } catch (e) {
                  debugPrint('Gagal membuka setelan Wi-Fi: $e');
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00E5FF),
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                elevation: 4,
                shadowColor: const Color(0xFF00E5FF).withOpacity(0.4),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.wifi_rounded, size: 13, color: Colors.black),
                  SizedBox(width: 4),
                  Text('Hubungkan', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCardTelemetri({
    required String label,
    required String nilai,
    Color warnaNilai = const Color(0xFF00E5FF),
    Widget? extraWidget,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 12.0),
      decoration: BoxDecoration(
        color: const Color(0xFF151233), // Biru gelap pekat
        borderRadius: BorderRadius.circular(20.0),
        border: Border.all(
          color: warnaNilai.withOpacity(0.2),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: warnaNilai.withOpacity(0.04),
            blurRadius: 10,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 9.5,
              color: Color(0xFF8E9BB4),
              fontWeight: FontWeight.bold,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (nilai.isNotEmpty)
                Expanded(
                  child: Text(
                    nilai,
                    style: TextStyle(
                      fontSize: 14.0,
                      fontWeight: FontWeight.w900,
                      color: warnaNilai,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              if (extraWidget != null) extraWidget,
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSignalIndicator(int rssi) {
    int bars = 0;
    if (rssi != 0) {
      if (rssi > -60) {
        bars = 4;
      } else if (rssi > -70) {
        bars = 3;
      } else if (rssi > -80) {
        bars = 2;
      } else if (rssi > -90) {
        bars = 1;
      }
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: List.generate(4, (index) {
        final height = 4.0 + (index * 2.5);
        final isActive = index < bars;
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 1.0),
          width: 3.0,
          height: height,
          decoration: BoxDecoration(
            color: isActive ? const Color(0xFF00E5FF) : Colors.white12,
            borderRadius: BorderRadius.circular(1.0),
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: const Color(0xFF00E5FF).withOpacity(0.5),
                      blurRadius: 4,
                      spreadRadius: 1,
                    )
                  ]
                : [],
          ),
        );
      }),
    );
  }

  Widget _buildNtpBadge(String status) {
    final bool isSuccess = status == 'SUCCESS' || status == 'SYNCD';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: isSuccess 
            ? const Color(0xFF00E5FF).withOpacity(0.2) 
            : const Color(0xFFFFB300).withOpacity(0.2),
        borderRadius: BorderRadius.circular(6.0),
        border: Border.all(
          color: isSuccess ? const Color(0xFF00E5FF) : const Color(0xFFFFB300),
          width: 1.0,
        ),
      ),
      child: Text(
        status == 'SUCCESS' ? 'SYNCD' : status,
        style: TextStyle(
          fontSize: 8.5,
          fontWeight: FontWeight.bold,
          color: isSuccess ? const Color(0xFF00E5FF) : const Color(0xFFFFB300),
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildMenuCapsule({
    required String label,
    required String emoji,
    required bool isOpen,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20.0),
      child: Container(
        height: 52.0,
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        decoration: BoxDecoration(
          color: isOpen ? const Color(0xFF1B1842) : const Color(0xFF151233),
          borderRadius: BorderRadius.circular(20.0),
          border: Border.all(
            color: isOpen
                ? const Color(0xFF9035FF).withOpacity(0.6)
                : const Color(0xFF00E5FF).withOpacity(0.12),
            width: 1.2,
          ),
          boxShadow: isOpen
              ? [
                  BoxShadow(
                    color: const Color(0xFF9035FF).withOpacity(0.18),
                    blurRadius: 14,
                    spreadRadius: 2,
                  )
                ]
              : [
                  const BoxShadow(
                    color: Colors.black12,
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  )
                ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Text(emoji, style: const TextStyle(fontSize: 16)),
                const SizedBox(width: 10),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    color: isOpen ? const Color(0xFF00E5FF) : Colors.white,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
            Icon(
              isOpen ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
              color: isOpen ? const Color(0xFF00E5FF) : Colors.white70,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // SUB-SETTINGS PANELS (Expanded Content)
  // ---------------------------------------------------------------------------

  Widget _buildRtcSettings(bool terhubung) {
    return Card(
      color: const Color(0xFF151233).withOpacity(0.5),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.white.withOpacity(0.05)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Sinkronisasi Waktu Jam',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.white),
            ),
            const SizedBox(height: 6),
            const Text(
              'Menyelaraskan waktu RTC lokal pada modul jam digital Anda secara akurat menggunakan penunjuk waktu di ponsel Anda.',
              style: TextStyle(fontSize: 11, color: Color(0xFF8E9BB4)),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton.icon(
                onPressed: terhubung ? _sinkronisasiWaktuHP : null,
                icon: const Icon(Icons.sync_alt, size: 16),
                label: const Text('SINKRONKAN WAKTU SEKARANG', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11.5)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00E5FF),
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRotasiSettings(bool terhubung) {
    return Card(
      color: const Color(0xFF151233).withOpacity(0.5),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.white.withOpacity(0.05)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            _buildRotasiTile(
              label: 'Tampilkan Jam',
              aktif: _showTime,
              durasi: _timeDur,
              padaAktifBerubah: (v) => _kirimRotasiBaru(showTime: v),
              padaDurasiBerubah: (v) => _kirimRotasiBaru(timeDur: v.toInt()),
            ),
            _buildRotasiTile(
              label: 'Tampilkan Tanggal',
              aktif: _showDate,
              durasi: _dateDur,
              padaAktifBerubah: (v) => _kirimRotasiBaru(showDate: v),
              padaDurasiBerubah: (v) => _kirimRotasiBaru(dateDur: v.toInt()),
            ),
            _buildRotasiTile(
              label: 'Tampilkan Tahun',
              aktif: _showYear,
              durasi: _yearDur,
              padaAktifBerubah: (v) => _kirimRotasiBaru(showYear: v),
              padaDurasiBerubah: (v) => _kirimRotasiBaru(yearDur: v.toInt()),
            ),
            _buildRotasiTile(
              label: 'Tampilkan Suhu RTC',
              aktif: _showTemp,
              durasi: _tempDur,
              padaAktifBerubah: (v) => _kirimRotasiBaru(showTemp: v),
              padaDurasiBerubah: (v) => _kirimRotasiBaru(tempDur: v.toInt()),
            ),
            const Divider(color: Colors.white10, height: 24),
            SwitchListTile(
              title: const Text('Format 24 Jam', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
              value: _h24,
              activeColor: const Color(0xFF00E5FF),
              onChanged: terhubung
                  ? (v) {
                      widget.websocketService.kirimPerintah('set_24h', v);
                    }
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWifiSettings(bool terhubung) {
    return Card(
      color: const Color(0xFF151233).withOpacity(0.5),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.white.withOpacity(0.05)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Pindai Wi-Fi Terdekat', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
                ElevatedButton.icon(
                  onPressed: terhubung && !_memuatWifi ? _pindaiWifiSekitar : null,
                  icon: _memuatWifi
                      ? const SizedBox(width: 12, height: 12, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                      : const Icon(Icons.search, size: 14),
                  label: const Text('SCAN', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF151233),
                    foregroundColor: const Color(0xFF00E5FF),
                    side: const BorderSide(color: Color(0xFF00E5FF), width: 0.8),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ],
            ),
            if (_jaringanWifi.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                height: 140,
                decoration: BoxDecoration(
                  color: const Color(0xFF0A091A),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white.withOpacity(0.05)),
                ),
                child: ListView.builder(
                  itemCount: _jaringanWifi.length,
                  itemBuilder: (context, idx) {
                    final net = _jaringanWifi[idx];
                    final ssidNet = net['ssid'] ?? '';
                    final rssiNet = net['rssi'] ?? 0;
                    final secure = net['secure'] ?? false;

                    return ListTile(
                      dense: true,
                      leading: Icon(
                        secure ? Icons.lock : Icons.lock_open,
                        size: 14,
                        color: Colors.white60,
                      ),
                      title: Text(ssidNet, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      subtitle: Text('Sinyal: $rssiNet dBm', style: const TextStyle(fontSize: 10)),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 10, color: Color(0xFF00E5FF)),
                      onTap: () => _tampilkanDialogHubungWifi(ssidNet),
                    );
                  },
                ),
              ),
            ],
            const Divider(color: Colors.white10, height: 24),
            _buildManualWifiForm(
              title: 'Pengaturan Access Point Jam (AP Mode)',
              ssidHint: 'SSID AP Baru',
              passHint: 'Password AP Baru (Min 8 Karakter)',
              ssidController: _apSsidController,
              passController: _apPassController,
              onPressed: () async {
                final sukses = await widget.apiService.aturWifiAp(
                  _apSsidController.text.trim(),
                  _apPassController.text.trim(),
                );
                _tampilkanSnackBarHasil(sukses, 'Konfigurasi AP berhasil diubah!');
              },
            ),
            const SizedBox(height: 12),
            _buildManualWifiForm(
              title: 'Hubungkan Manual ke Router Rumah (STA Mode)',
              ssidHint: 'Nama Wi-Fi Router',
              passHint: 'Password Wi-Fi',
              ssidController: _staSsidController,
              passController: _staPassController,
              onPressed: () async {
                final sukses = await widget.apiService.aturWifiSta(
                  _staSsidController.text.trim(),
                  _staPassController.text.trim(),
                );
                _tampilkanSnackBarHasil(sukses, 'Menyambungkan Jam ke Router...');
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSistemSettings(bool terhubung) {
    return Card(
      color: const Color(0xFF151233).withOpacity(0.5),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.white.withOpacity(0.05)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // -------------------------------------------------------------
            // TOMBOL PENYIMPANAN MANUAL RAM KE LITTLEFS
            // -------------------------------------------------------------
            const Text(
              'Simpan Konfigurasi ke Flash',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 6),
            const Text(
              'Warna yang Anda atur bekerja langsung di RAM ESP. Simpan permanen agar pengaturan tidak hilang saat jam digital dimatikan.',
              style: TextStyle(fontSize: 11, color: Color(0xFF8E9BB4)),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 44,
              child: ElevatedButton.icon(
                onPressed: terhubung
                    ? () {
                        widget.websocketService.kirimPerintah('save_config', true);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Konfigurasi berhasil disimpan ke LittleFS ESP!'),
                            backgroundColor: Colors.green,
                          ),
                        );
                      }
                    : null,
                icon: const Icon(Icons.save, size: 16),
                label: const Text('SIMPAN PERMANEN KE FLASH', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF9035FF),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
            const Divider(color: Colors.white10, height: 24),
            const Text(
              'Kontrol Reset & Restart',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 44,
                    child: ElevatedButton.icon(
                      onPressed: terhubung ? () => _tampilkanDialogKonfirmasiSistem('restart') : null,
                      icon: const Icon(Icons.restart_alt, size: 16),
                      label: const Text('RESTART', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2C2A4A),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 44,
                    child: ElevatedButton.icon(
                      onPressed: terhubung ? () => _tampilkanDialogKonfirmasiSistem('reset') : null,
                      icon: const Icon(Icons.restore, size: 16),
                      label: const Text('RESET PABRIK', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF3B30),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRotasiTile({
    required String label,
    required bool aktif,
    required int durasi,
    required ValueChanged<bool> padaAktifBerubah,
    required ValueChanged<double> padaDurasiBerubah,
  }) {
    final terhubung = widget.websocketService.apakahTerhubung;
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5)),
            Switch(
              value: aktif,
              activeColor: const Color(0xFF00E5FF),
              onChanged: terhubung ? padaAktifBerubah : null,
            ),
          ],
        ),
        if (aktif)
          Row(
            children: [
              const Text('Durasi: ', style: TextStyle(fontSize: 11, color: Color(0xFF8E9BB4))),
              Expanded(
                child: Slider(
                  value: durasi.toDouble().clamp(1, 30),
                  min: 1,
                  max: 30,
                  activeColor: const Color(0xFF00E5FF),
                  onChanged: terhubung ? padaDurasiBerubah : null,
                ),
              ),
              Text('$durasi dtk', style: const TextStyle(fontSize: 11, fontFamily: 'monospace')),
            ],
          ),
      ],
    );
  }

  Widget _buildManualWifiForm({
    required String title,
    required String ssidHint,
    required String passHint,
    required TextEditingController ssidController,
    required TextEditingController passController,
    required VoidCallback onPressed,
  }) {
    final terhubung = widget.websocketService.apakahTerhubung;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Colors.white)),
        const SizedBox(height: 6),
        TextField(
          controller: ssidController,
          decoration: InputDecoration(
            hintText: ssidHint,
            hintStyle: const TextStyle(color: Colors.grey, fontSize: 12),
            filled: true,
            fillColor: const Color(0xFF0A091A),
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
          ),
          style: const TextStyle(fontSize: 12),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: passController,
          decoration: InputDecoration(
            hintText: passHint,
            hintStyle: const TextStyle(color: Colors.grey, fontSize: 12),
            filled: true,
            fillColor: const Color(0xFF0A091A),
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
          ),
          style: const TextStyle(fontSize: 12),
          obscureText: true,
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          height: 38,
          child: ElevatedButton(
            onPressed: terhubung ? onPressed : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00E5FF),
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('TERAPKAN', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // DATA OPERATIONS
  // ---------------------------------------------------------------------------

  void _kirimRotasiBaru({
    bool? showTime,
    int? timeDur,
    bool? showDate,
    int? dateDur,
    bool? showYear,
    int? yearDur,
    bool? showTemp,
    int? tempDur,
  }) {
    final payload = {
      'show_time': showTime ?? _showTime,
      'time_dur': timeDur ?? _timeDur,
      'show_date': showDate ?? _showDate,
      'date_dur': dateDur ?? _dateDur,
      'show_year': showYear ?? _showYear,
      'year_dur': yearDur ?? _yearDur,
      'show_temp': showTemp ?? _showTemp,
      'temp_dur': tempDur ?? _tempDur,
    };
    widget.websocketService.kirimRotasi(payload);
  }

  Future<void> _sinkronisasiWaktuHP() async {
    final sekarang = DateTime.now();
    final dataWaktu = {
      'tahun': sekarang.year,
      'bulan': sekarang.month,
      'hari': sekarang.day,
      'jam': sekarang.hour,
      'menit': sekarang.minute,
      'detik': sekarang.second,
    };

    final res = await widget.apiService.aturWaktuHP(dataWaktu);
    _tampilkanSnackBarHasil(res, 'Jam berhasil disinkronisasi dengan HP!');
  }

  Future<void> _pindaiWifiSekitar() async {
    setState(() {
      _memuatWifi = true;
    });

    final data = await widget.apiService.pindaiWifi();
    if (mounted) {
      setState(() {
        _memuatWifi = false;
        if (data['status'] == 'ok') {
          _jaringanWifi = data['networks'] ?? [];
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Pencarian Wi-Fi gagal. Coba lagi.')),
          );
        }
      });
    }
  }

  void _tampilkanDialogHubungWifi(String ssid) {
    final TextEditingController passCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF151233),
          title: Text('Hubungkan ke $ssid', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
          content: TextField(
            controller: passCtrl,
            decoration: const InputDecoration(
              labelText: 'Password Wi-Fi',
              labelStyle: TextStyle(color: Colors.grey, fontSize: 12),
              focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFF00E5FF))),
            ),
            obscureText: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context);
                final sukses = await widget.apiService.aturWifiSta(ssid, passCtrl.text.trim());
                _tampilkanSnackBarHasil(sukses, 'Menyambungkan jam ke $ssid...');
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00E5FF), foregroundColor: Colors.black),
              child: const Text('HUBUNGKAN', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  void _tampilkanDialogKonfirmasiSistem(String tindakan) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF151233),
          title: Text(tindakan == 'restart' ? 'Restart Jam' : 'Reset Pabrik', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
          content: Text(
            tindakan == 'restart'
                ? 'Apakah Anda yakin ingin memicu restart pada jam digital?'
                : 'PENTING: Seluruh alarm, preset, dan konfigurasi Wi-Fi akan dihapus dan jam akan direset ke pengaturan awal. Lanjutkan?',
            style: const TextStyle(fontSize: 12),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context);
                if (tindakan == 'restart') {
                  widget.websocketService.kirimPerintah('reboot', true);
                } else {
                  await widget.apiService.perintahSistem('reset');
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: tindakan == 'restart' ? const Color(0xFF2C2A4A) : const Color(0xFFFF3B30),
              ),
              child: Text(tindakan == 'restart' ? 'RESTART' : 'RESET'),
            ),
          ],
        );
      },
    );
  }

  void _tampilkanSnackBarHasil(bool sukses, String pesanSukses) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(sukses ? pesanSukses : 'Gagal mengirim perintah!'),
          backgroundColor: sukses ? Colors.green : const Color(0xFFFF3B30),
        ),
      );
    }
  }

  String _formatUptime(int totalDetik) {
    if (totalDetik <= 0) return '0m';
    final menit = totalDetik ~/ 60;
    if (menit < 60) return '${menit}m';
    final jam = menit ~/ 60;
    final sisaMenit = menit % 60;
    return '${jam}h ${sisaMenit}m';
  }
}




