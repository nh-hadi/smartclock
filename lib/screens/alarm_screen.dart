import 'package:flutter/material.dart';
import '../services/esp_api_service.dart';
import '../services/esp_websocket_service.dart';

// ─── Konstanta Tema Dark Blue (sama dengan SettingScreen) ───────────────
const Color _kPrimary      = Color(0xFF00E5FF); // Cyan Neon
const Color _kSecondary    = Color(0xFF9035FF); // Purple Cyber
const Color _kBg           = Color(0xFF080616); // Deep Dark Space Blue
const Color _kCard         = Color(0xFF151233); // Glass dark card base
const Color _kCardBorder   = Color(0xFF00E5FF); // Cyan border
const Color _kSubtleText   = Color(0xFF8E9BB4); // Abu teks sekunder

class AlarmScreen extends StatefulWidget {
  final EspApiService apiService;
  final EspWebsocketService websocketService;

  const AlarmScreen({
    super.key,
    required this.apiService,
    required this.websocketService,
  });

  @override
  State<AlarmScreen> createState() => _AlarmScreenState();
}

class _AlarmScreenState extends State<AlarmScreen> {
  // ─── Data alarm ────────────────────────────────────────────────────────
  List<dynamic> _daftarAlarm = [];
  bool _memuat = true;
  bool _sedangBerdering = false;

  // ─── Form "Atur Alarm" ─────────────────────────────────────────────────
  TimeOfDay _waktuTerpilih = const TimeOfDay(hour: 5, minute: 0);
  List<bool> _hariDipilih = List.generate(7, (_) => false);
  final TextEditingController _labelCtrl =
      TextEditingController(text: 'Bangun Pagi, Sholat, dll.');

  // ID alarm yang sedang diedit (kosong = alarm baru)
  String _editId = '';

  final List<String> _namaHari = ['M', 'S', 'S', 'R', 'K', 'J', 'S'];

  @override
  void initState() {
    super.initState();
    _muatAlarm();
  }

  @override
  void dispose() {
    _labelCtrl.dispose();
    super.dispose();
  }

  // ─── API ──────────────────────────────────────────────────────────────
  Future<void> _muatAlarm() async {
    try {
      final list = await widget.apiService.ambilDaftarAlarm();
      if (mounted) {
        setState(() {
          _daftarAlarm = list;
          _memuat = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _memuat = false);
    }
  }

  Future<void> _simpanAlarm() async {
    final daysPayload = <int>[];
    for (int i = 0; i < 7; i++) {
      if (_hariDipilih[i]) daysPayload.add(i);
    }

    final payload = {
      'id': _editId,
      'hour': _waktuTerpilih.hour,
      'minute': _waktuTerpilih.minute,
      'active': true,
      'label': _labelCtrl.text,
      'days': daysPayload,
    };

    setState(() => _memuat = true);
    final sukses = await widget.apiService.simpanAlarm(payload);
    if (sukses) {
      // Reset form
      setState(() {
        _editId = '';
        _waktuTerpilih = const TimeOfDay(hour: 5, minute: 0);
        _hariDipilih = List.generate(7, (_) => false);
        _labelCtrl.text = 'Bangun Pagi, Sholat, dll.';
      });
      _muatAlarm();
    } else {
      setState(() => _memuat = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal menyimpan alarm')),
        );
      }
    }
  }

  Future<void> _toggleAktifAlarm(Map<String, dynamic> alarm) async {
    final payload = {
      'id': alarm['id'],
      'hour': alarm['hour'],
      'minute': alarm['minute'],
      'active': !(alarm['active'] ?? false),
      'label': alarm['label'] ?? '',
      'days': alarm['days'] ?? [],
    };
    setState(() => _memuat = true);
    final sukses = await widget.apiService.simpanAlarm(payload);
    if (sukses) {
      _muatAlarm();
    } else {
      if (mounted) {
        setState(() => _memuat = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal mengubah status alarm')),
        );
      }
    }
  }

  Future<void> _hapusAlarm(String id) async {
    setState(() => _memuat = true);
    final sukses = await widget.apiService.hapusAlarm(id);
    if (sukses) {
      _muatAlarm();
    } else {
      if (mounted) {
        setState(() => _memuat = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal menghapus alarm')),
        );
      }
    }
  }

  Future<void> _hentikanDeringBuzzer() async {
    final sukses = await widget.apiService.hentikanAlarm();
    if (sukses) {
      setState(() => _sedangBerdering = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Alarm berhasil dihentikan!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  // ─── Pilih waktu via time picker ──────────────────────────────────────
  Future<void> _bukaPilihWaktu() async {
    final hasil = await showTimePicker(
      context: context,
      initialTime: _waktuTerpilih,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: _kPrimary,
              onPrimary: Colors.black,
              onSurface: Colors.white,
              surface: Color(0xFF151233),
            ),
          ),
          child: child!,
        );
      },
    );
    if (hasil != null) setState(() => _waktuTerpilih = hasil);
  }

  // ─── Isi form untuk edit alarm ────────────────────────────────────────
  void _isiFormEdit(Map<String, dynamic> alarm) {
    setState(() {
      _editId = alarm['id'] ?? '';
      _waktuTerpilih = TimeOfDay(
        hour: alarm['hour'] ?? 7,
        minute: alarm['minute'] ?? 0,
      );
      _labelCtrl.text = alarm['label'] ?? '';
      List<dynamic> days = alarm['days'] ?? [];
      _hariDipilih = List.generate(7, (i) => days.contains(i));
    });
  }

  // ─── FORMAT WAKTU ──────────────────────────────────────────────────────
  String _formatWaktu(TimeOfDay t) {
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  // ════════════════════════════════════════════════════════════
  // BUILD
  // ════════════════════════════════════════════════════════════
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kBg,
      body: StreamBuilder<Map<String, dynamic>>(
        stream: widget.websocketService.statusStream,
        builder: (context, wsSnapshot) {
          if (wsSnapshot.hasData) {
            _sedangBerdering = wsSnapshot.data!['ringing'] ?? false;
          }

          return Column(
            children: [
              // Banner alarm berdering
              if (_sedangBerdering) _buildBannerBerdering(),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── FORM ATUR ALARM ──────────────────────────────
                      _buildFormAturAlarm(),
                      const SizedBox(height: 20),

                      // ── DAFTAR ALARM ─────────────────────────────────
                      _buildHeaderDaftar(),
                      const SizedBox(height: 10),
                      _buildDaftarAlarm(),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // ─── Widget: Banner berdering ─────────────────────────────────────────
  Widget _buildBannerBerdering() {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFF3B30), Color(0xFF8B0000)],
        ),
        border: Border(
          bottom: BorderSide(color: const Color(0xFFFF3B30).withOpacity(0.5), width: 1.5),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFF3B30).withOpacity(0.2),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.ring_volume_rounded, color: Colors.white, size: 18),
              ),
              const SizedBox(width: 12),
              const Text(
                'JAM SEDANG BERDERING!',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 0.8),
              ),
            ],
          ),
          ElevatedButton(
            onPressed: _hentikanDeringBuzzer,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFF8B0000),
              elevation: 4,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('HENTIKAN', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 11, letterSpacing: 0.5)),
          ),
        ],
      ),
    );
  }

  // ─── Widget: Form "Atur Alarm" ────────────────────────────────────────
  Widget _buildFormAturAlarm() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF151233).withOpacity(0.65),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFF00E5FF).withOpacity(0.18), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF00E5FF).withOpacity(0.06),
            blurRadius: 20,
            spreadRadius: 1,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            // Garis pendar gradasi tipis di bagian atas card
            Positioned(
              top: 0, left: 0, right: 0,
              child: Container(
                height: 3,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF9035FF), Color(0xFF00E5FF)],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  // ── Header "Atur Alarm"
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF00E5FF).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.alarm_outlined, color: _kPrimary, size: 18),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'Atur Alarm',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  // ── Display waktu besar + ikon jam
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0A091A),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFF00E5FF).withOpacity(0.25), width: 1.2),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF00E5FF).withOpacity(0.03),
                          blurRadius: 10,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _formatWaktu(_waktuTerpilih),
                          style: const TextStyle(
                            fontSize: 46,
                            fontWeight: FontWeight.w900,
                            color: _kPrimary,
                            letterSpacing: 2,
                            shadows: [
                              Shadow(
                                color: Color(0xFF00E5FF),
                                blurRadius: 15,
                              ),
                            ],
                          ),
                        ),
                        GestureDetector(
                          onTap: _bukaPilihWaktu,
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xFF00E5FF).withOpacity(0.12),
                              shape: BoxShape.circle,
                              border: Border.all(color: const Color(0xFF00E5FF).withOpacity(0.4), width: 1.2),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF00E5FF).withOpacity(0.2),
                                  blurRadius: 8,
                                )
                              ],
                            ),
                            child: const Icon(Icons.access_time_rounded, color: _kPrimary, size: 20),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ── Label "ULANGI HARI"
                  const Text(
                    'ULANGI HARI',
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w800,
                      color: _kPrimary,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // ── Tombol pilih hari (lingkaran)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: List.generate(7, (i) {
                      final dipilih = _hariDipilih[i];
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _hariDipilih[i] = !dipilih;
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: dipilih ? const Color(0xFF00E5FF).withOpacity(0.15) : const Color(0xFF0A091A),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: dipilih ? _kPrimary : const Color(0xFF2A2850),
                              width: 1.5,
                            ),
                            boxShadow: dipilih
                                ? [
                                    BoxShadow(
                                      color: _kPrimary.withOpacity(0.3),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    )
                                  ]
                                : [],
                          ),
                          child: Center(
                            child: Text(
                              _namaHari[i],
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: dipilih ? _kPrimary : _kSubtleText,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),

                  const SizedBox(height: 20),

                  // ── Label "LABEL ALARM"
                  const Text(
                    'LABEL ALARM',
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w800,
                      color: _kPrimary,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // ── Input label
                  TextField(
                    controller: _labelCtrl,
                    style: const TextStyle(fontSize: 13, color: Colors.white, fontWeight: FontWeight.w600),
                    decoration: InputDecoration(
                      hintText: 'Bangun Pagi, Sholat, dll.',
                      hintStyle: const TextStyle(color: Color(0xFF5A5A7A), fontSize: 12),
                      filled: true,
                      fillColor: const Color(0xFF0A091A),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFF2A2850)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFF2A2850)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: _kPrimary, width: 1.2),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ── Tombol Simpan Alarm
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [_kSecondary, _kPrimary.withOpacity(0.95)],
                        ),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: _kPrimary.withOpacity(0.25),
                            blurRadius: 12,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: ElevatedButton(
                        onPressed: _memuat ? null : _simpanAlarm,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          disabledBackgroundColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: _memuat
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              )
                            : Text(
                                _editId.isEmpty ? 'SIMPAN ALARM' : 'PERBARUI ALARM',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                  letterSpacing: 1.0,
                                ),
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Widget: Header "Daftar Alarm" ────────────────────────────────────
  Widget _buildHeaderDaftar() {
    return const Row(
      children: [
        Icon(Icons.format_list_bulleted_rounded, color: _kPrimary, size: 20),
        SizedBox(width: 8),
        Text(
          'Daftar Alarm',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  // ─── Widget: Daftar alarm ─────────────────────────────────────────────
  Widget _buildDaftarAlarm() {
    if (_memuat) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: CircularProgressIndicator(color: _kPrimary),
        ),
      );
    }

    if (_daftarAlarm.isEmpty) {
      return Container(
        margin: const EdgeInsets.only(top: 8),
        padding: const EdgeInsets.symmetric(vertical: 32),
        width: double.infinity,
        decoration: BoxDecoration(
          color: const Color(0xFF151233).withOpacity(0.4),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFF00E5FF).withOpacity(0.1), width: 1.0),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF00E5FF).withOpacity(0.05),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.alarm_off_rounded, size: 40, color: Colors.grey[700]),
            ),
            const SizedBox(height: 12),
            Text(
              'Belum ada alarm aktif',
              style: TextStyle(color: Colors.grey[600], fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      );
    }

    return Column(
      children: _daftarAlarm.map<Widget>((alarm) {
        final id = alarm['id'] ?? '';
        final hour = alarm['hour'] ?? 0;
        final minute = alarm['minute'] ?? 0;
        final active = alarm['active'] ?? false;
        final label = alarm['label'] ?? 'Alarm';
        final List<dynamic> days = alarm['days'] ?? [];

        final stringWaktu =
            '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: const Color(0xFF151233).withOpacity(0.65),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: active
                  ? const Color(0xFF00E5FF).withOpacity(0.35)
                  : const Color(0xFF2A2850).withOpacity(0.4),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: active ? const Color(0xFF00E5FF).withOpacity(0.05) : Colors.black12,
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => _isiFormEdit(alarm),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
              child: Row(
                children: [
                  // Waktu + label + hari
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              stringWaktu,
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.w900,
                                color: active ? _kPrimary : Colors.grey[600],
                                letterSpacing: 1.5,
                                shadows: active
                                    ? const [Shadow(color: Color(0xFF00E5FF), blurRadius: 10)]
                                    : null,
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (active)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF00E5FF).withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: const Color(0xFF00E5FF).withOpacity(0.3), width: 0.8),
                                ),
                                child: const Text(
                                  'AKTIF',
                                  style: TextStyle(
                                    fontSize: 8,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF00E5FF),
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          label,
                          style: TextStyle(
                            fontSize: 12, 
                            color: active ? const Color(0xFF8E9BB4) : Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 12),
                        // Hari aktif
                        Row(
                          children: List.generate(7, (i) {
                            final hariAktif = days.contains(i);
                            return Container(
                              margin: const EdgeInsets.only(right: 5),
                              width: 22,
                              height: 22,
                              decoration: BoxDecoration(
                                color: hariAktif
                                    ? const Color(0xFF00E5FF).withOpacity(0.15)
                                    : const Color(0xFF0A091A),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: hariAktif ? _kPrimary : const Color(0xFF2A2850),
                                  width: 1.2,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  _namaHari[i],
                                  style: TextStyle(
                                    fontSize: 8.5,
                                    fontWeight: FontWeight.w800,
                                    color: hariAktif ? _kPrimary : _kSubtleText.withOpacity(0.6),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      ],
                    ),
                  ),

                  // Switch + tombol hapus
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Switch(
                        value: active,
                        activeColor: _kPrimary,
                        activeTrackColor: _kPrimary.withOpacity(0.25),
                        inactiveThumbColor: Colors.grey[600],
                        inactiveTrackColor: const Color(0xFF0A091A),
                        onChanged: (_) => _toggleAktifAlarm(alarm),
                      ),
                      const SizedBox(height: 4),
                      IconButton(
                        icon: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.redAccent.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 18),
                        ),
                        onPressed: () => _showDialogHapus(id),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  // ─── Dialog hapus ─────────────────────────────────────────────────────
  void _showDialogHapus(String id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _kCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: _kCardBorder.withOpacity(0.2)),
        ),
        title: const Text('Hapus Alarm', style: TextStyle(color: Colors.white)),
        content: const Text(
            'Apakah Anda yakin ingin menghapus alarm ini secara permanen?',
            style: TextStyle(color: _kSubtleText)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal', style: TextStyle(color: _kSubtleText)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _hapusAlarm(id);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
