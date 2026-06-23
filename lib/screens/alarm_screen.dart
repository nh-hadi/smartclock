import 'package:flutter/material.dart';
import '../services/esp_api_service.dart';
import '../services/esp_websocket_service.dart';

// Warna tema ungu/indigo sesuai gambar referensi
const Color _kPrimary = Color(0xFF5B5BD6);      // ungu indigo utama
const Color _kPrimaryLight = Color(0xFFEEEEFF); // background card terang
const Color _kBg = Color(0xFFF0F0FA);           // background layar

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
  // â”€â”€â”€ Data alarm â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  List<dynamic> _daftarAlarm = [];
  bool _memuat = true;
  bool _sedangBerdering = false;

  // â”€â”€â”€ Form "Atur Alarm" â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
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

  // â”€â”€â”€ API â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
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

  // â”€â”€â”€ Pilih waktu via time picker â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  Future<void> _bukaPilihWaktu() async {
    final hasil = await showTimePicker(
      context: context,
      initialTime: _waktuTerpilih,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: _kPrimary,
              onPrimary: Colors.white,
              onSurface: Colors.black87,
            ),
          ),
          child: child!,
        );
      },
    );
    if (hasil != null) setState(() => _waktuTerpilih = hasil);
  }

  // â”€â”€â”€ Isi form untuk edit alarm â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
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

  // â”€â”€â”€ FORMAT WAKTU â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  String _formatWaktu(TimeOfDay t) {
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  // â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•
  // BUILD
  // â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•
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
                      // â”€â”€ FORM ATUR ALARM â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
                      _buildFormAturAlarm(),
                      const SizedBox(height: 20),

                      // â”€â”€ DAFTAR ALARM â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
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

  // â”€â”€â”€ Widget: Banner berdering â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  Widget _buildBannerBerdering() {
    return Container(
      color: Colors.redAccent,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Row(children: [
            Icon(Icons.warning_amber_rounded, color: Colors.white),
            SizedBox(width: 10),
            Text('Jam sedang berdering!',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ]),
          ElevatedButton(
            onPressed: _hentikanDeringBuzzer,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('HENTIKAN', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  // â”€â”€â”€ Widget: Form "Atur Alarm" â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  Widget _buildFormAturAlarm() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: _kPrimary.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // â”€â”€ Header "Atur Alarm"
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
            child: Row(
              children: [
                Icon(Icons.alarm_outlined, color: Colors.grey[700], size: 20),
                const SizedBox(width: 8),
                Text(
                  'Atur Alarm',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.grey[800],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // â”€â”€ Display waktu besar + ikon jam
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            decoration: BoxDecoration(
              color: _kPrimaryLight,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _formatWaktu(_waktuTerpilih),
                  style: const TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.w800,
                    color: _kPrimary,
                    letterSpacing: 3,
                  ),
                ),
                GestureDetector(
                  onTap: _bukaPilihWaktu,
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: _kPrimary.withValues(alpha: 0.15),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                    child: const Icon(Icons.access_time, color: _kPrimary, size: 22),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // â”€â”€ Label "ULANGI HARI"
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              'ULANGI HARI',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: Color(0xFF8888BB),
                letterSpacing: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 10),

          // â”€â”€ Tombol pilih hari (lingkaran)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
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
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: dipilih ? _kPrimary : _kPrimaryLight,
                      shape: BoxShape.circle,
                      boxShadow: dipilih
                          ? [
                              BoxShadow(
                                color: _kPrimary.withValues(alpha: 0.35),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              )
                            ]
                          : [],
                    ),
                    child: Center(
                      child: Text(
                        _namaHari[i],
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: dipilih ? Colors.white : const Color(0xFF8888BB),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),

          const SizedBox(height: 20),

          // â”€â”€ Label "LABEL ALARM"
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              'LABEL ALARM',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: Color(0xFF8888BB),
                letterSpacing: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 8),

          // â”€â”€ Input label
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: _labelCtrl,
              style: const TextStyle(fontSize: 14, color: Colors.black87),
              decoration: InputDecoration(
                hintText: 'Bangun Pagi, Sholat, dll.',
                hintStyle: TextStyle(color: Colors.grey[400]),
                filled: true,
                fillColor: _kPrimaryLight,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: _kPrimary, width: 1.5),
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // â”€â”€ Tombol Simpan Alarm
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _memuat ? null : _simpanAlarm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _kPrimary,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: _kPrimary.withValues(alpha: 0.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 4,
                  shadowColor: _kPrimary.withValues(alpha: 0.4),
                ),
                child: _memuat
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Text(
                        _editId.isEmpty ? 'Simpan Alarm' : 'Perbarui Alarm',
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w700),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // â”€â”€â”€ Widget: Header "Daftar Alarm" â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  Widget _buildHeaderDaftar() {
    return Row(
      children: [
        const Icon(Icons.format_list_bulleted_rounded,
            color: _kPrimary, size: 20),
        const SizedBox(width: 8),
        Text(
          'Daftar Alarm',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: Colors.grey[800],
          ),
        ),
      ],
    );
  }

  // â”€â”€â”€ Widget: Daftar alarm â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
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
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          children: [
            Icon(Icons.alarm_off_rounded, size: 52, color: Colors.grey[300]),
            const SizedBox(height: 10),
            Text('Belum ada alarm aktif',
                style: TextStyle(color: Colors.grey[400], fontSize: 14)),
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
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: active
                  ? _kPrimary.withValues(alpha: 0.25)
                  : Colors.grey.withValues(alpha: 0.1),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: _kPrimary.withValues(alpha: 0.05),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => _isiFormEdit(alarm),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 10, 14),
              child: Row(
                children: [
                  // Waktu + label
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          stringWaktu,
                          style: TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.w800,
                            color: active ? _kPrimary : Colors.grey[400],
                            letterSpacing: 2,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          label,
                          style: TextStyle(
                              fontSize: 13, color: Colors.grey[500]),
                        ),
                        const SizedBox(height: 10),
                        // Hari aktif
                        Row(
                          children: List.generate(7, (i) {
                            final aktif = days.contains(i);
                            return Container(
                              margin: const EdgeInsets.only(right: 5),
                              width: 26,
                              height: 26,
                              decoration: BoxDecoration(
                                color: aktif
                                    ? _kPrimary
                                    : _kPrimaryLight,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  _namaHari[i],
                                  style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w700,
                                    color: aktif
                                        ? Colors.white
                                        : const Color(0xFF8888BB),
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
                    children: [
                      Switch(
                        value: active,
                        activeThumbColor: _kPrimary,
                        trackColor: MaterialStateProperty.resolveWith((s) => s.contains(MaterialState.selected) ? _kPrimary.withValues(alpha:0.3) : null), //trackColor: _kPrimary.withValues(alpha: 0.3),
                        onChanged: (_) => _toggleAktifAlarm(alarm),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline,
                            color: Colors.redAccent, size: 20),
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

  // â”€â”€â”€ Dialog hapus â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  void _showDialogHapus(String id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Hapus Alarm'),
        content: const Text(
            'Apakah Anda yakin ingin menghapus alarm ini secara permanen?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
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
