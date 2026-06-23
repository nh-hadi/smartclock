import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../services/esp_api_service.dart';
import '../services/esp_websocket_service.dart';

// ─── Konstanta Tema (sama dengan AlarmScreen) ───────────────
const Color _kPrimary    = Color(0xFF5B5BD6); // ungu indigo
const Color _kPrimaryLt  = Color(0xFFEEEEFF); // latar muda
const Color _kBg         = Color(0xFFF0F0FA); // background layar

class ControlScreen extends StatefulWidget {
  final EspApiService apiService;
  final EspWebsocketService websocketService;

  const ControlScreen({
    super.key,
    required this.apiService,
    required this.websocketService,
  });

  @override
  State<ControlScreen> createState() => _ControlScreenState();
}

class _ControlScreenState extends State<ControlScreen> {
  // ─── Warna aktif ───────────────────────────────────────────
  int _r = 131, _g = 0, _b = 254; // default #8300FE

  // ─── Daftar efek dari ESP ───────────────────────────────────
  List<String> _daftarEfek = [];
  bool _memuatEfek = true;

  // ─── State form Mode & Efek ────────────────────────────────
  int _efekTerpilih   = 0;   // index efek
  int _targetTerpilih = 0;   // 0 = Satu Warna (Semua), 1 = Segmen Jam, 2 = Frame
  int _durasi         = 10;
  bool _livePreview   = false;

  // ─── Antrian playlist ──────────────────────────────────────
  final List<Map<String, dynamic>> _antrian = [];

  Map<String, dynamic> _statusData = {};

  @override
  void initState() {
    super.initState();
    _muatDaftarEfek();
  }

  Future<void> _muatDaftarEfek() async {
    try {
      final list = await widget.apiService.ambilDaftarMode();
      if (mounted) {
        setState(() {
          _daftarEfek = list.isNotEmpty ? list : ['Static (Solid Color)', 'Blink', 'Breath', 'Rainbow', 'Chase'];
          _memuatEfek = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _daftarEfek = ['Static (Solid Color)', 'Blink', 'Breath', 'Rainbow', 'Chase'];
          _memuatEfek = false;
        });
      }
    }
  }

  // Hex string dari RGB
  String get _hexStr =>
      '#${_r.toRadixString(16).padLeft(2, '0')}${_g.toRadixString(16).padLeft(2, '0')}${_b.toRadixString(16).padLeft(2, '0')}'.toUpperCase();

  Color get _warnaAktif => Color.fromARGB(255, _r, _g, _b);

  void _padaWarnaBerubah(int r, int g, int b) {
    setState(() { _r = r; _g = g; _b = b; });
    if (_livePreview) {
      widget.websocketService.kirimWarnaJamRealtime(
          '#${r.toRadixString(16).padLeft(2, '0')}${g.toRadixString(16).padLeft(2, '0')}${b.toRadixString(16).padLeft(2, '0')}');
    }
  }

  // Simpan ke antrian playlist
  void _simpanKePlaylist() {
    final namaEfek = _daftarEfek.isNotEmpty && _efekTerpilih < _daftarEfek.length
        ? _daftarEfek[_efekTerpilih]
        : 'Static (Solid Color)';
    setState(() {
      _antrian.add({
        'warna': _warnaAktif,
        'hex': _hexStr,
        'efek': namaEfek,
        'target': _targetTerpilih == 0 ? 'Satu Warna (Semua)' : _targetTerpilih == 1 ? 'Segmen Jam' : 'Frame BG',
        'durasi': _durasi,
      });
    });
  }

  void _hapusDariAntrian(int index) {
    setState(() { _antrian.removeAt(index); });
  }

  // ═══════════════════════════════════════════════════════════
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kBg,
      body: StreamBuilder<Map<String, dynamic>>(
        stream: widget.websocketService.statusStream,
        builder: (context, snapshot) {

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── 1. RODA WARNA ────────────────────────────
                _buildKartu(child: Column(children: [
                  const SizedBox(height: 8),
                  NixieColorWheel(
                    r: _r, g: _g, b: _b,
                    padaWarnaBerubah: _padaWarnaBerubah,
                  ),
                  const SizedBox(height: 16),
                  // Preview kotak warna + hex label
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 36, height: 36,
                        decoration: BoxDecoration(
                          color: _warnaAktif,
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: [
                            BoxShadow(
                              color: _warnaAktif.withValues(alpha: 0.4),
                              blurRadius: 10, spreadRadius: 2,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _hexStr,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: Colors.black87,
                              fontFamily: 'monospace',
                            ),
                          ),
                          Text(
                            'RGB Active Color',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                ])),
                const SizedBox(height: 16),

                // ── 2. MODE & EFEK ────────────────────────────
                _buildKartu(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(children: [
                          const Icon(Icons.tune_rounded, color: _kPrimary, size: 18),
                          const SizedBox(width: 8),
                          const Text('Mode & Efek',
                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.black87)),
                        ]),
                        // Toggle Live Preview
                        GestureDetector(
                          onTap: () => setState(() => _livePreview = !_livePreview),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: _livePreview ? _kPrimary : Colors.grey[200],
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              _livePreview ? 'LIVE PREVIEW: ON' : 'LIVE PREVIEW: OFF',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                color: _livePreview ? Colors.white : Colors.grey[600],
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // Label + Dropdown Pilih Animasi
                    _buildLabel('PILIH ANIMASI'),
                    const SizedBox(height: 6),
                    _buildDropdown(
                      prefixIcon: Icons.animation,
                      value: _efekTerpilih < _daftarEfek.length ? _efekTerpilih : 0,
                      items: _memuatEfek
                          ? [const DropdownMenuItem(value: 0, child: Text('Memuat...'))]
                          : List.generate(_daftarEfek.length, (i) =>
                              DropdownMenuItem(value: i, child: Text(_daftarEfek[i]))),
                      onChanged: (v) => setState(() => _efekTerpilih = v ?? 0),
                    ),
                    const SizedBox(height: 14),

                    // Label + Dropdown Target Tampilan
                    _buildLabel('Target Tampilan'),
                    const SizedBox(height: 6),
                    _buildDropdown(
                      value: _targetTerpilih,
                      items: const [
                        DropdownMenuItem(value: 0, child: Text('Satu Warna (Semua)')),
                        DropdownMenuItem(value: 1, child: Text('Segmen Jam')),
                        DropdownMenuItem(value: 2, child: Text('Frame Background')),
                      ],
                      onChanged: (v) => setState(() => _targetTerpilih = v ?? 0),
                    ),
                    const SizedBox(height: 14),

                    // Label + Input Durasi
                    _buildLabel('DURASI (S)'),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                      decoration: BoxDecoration(
                        color: _kPrimaryLt,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: TextFormField(
                        initialValue: _durasi.toString(),
                        keyboardType: TextInputType.number,
                        style: const TextStyle(fontSize: 14, color: Colors.black87),
                        decoration: const InputDecoration(border: InputBorder.none),
                        onChanged: (v) {
                          final val = int.tryParse(v);
                          if (val != null) setState(() => _durasi = val);
                        },
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Tombol Simpan ke Playlist
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF7C6FFF), Color(0xFF5B5BD6)],
                          ),
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: _kPrimary.withValues(alpha: 0.35),
                              blurRadius: 12, offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: _simpanKePlaylist,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          child: const Text(
                            'Simpan ke Playlist',
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                  ],
                )),
                const SizedBox(height: 16),

                // ── 3. ANTRIAN ANIMASI ────────────────────────
                _buildKartu(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      const Icon(Icons.queue_music_rounded, color: _kPrimary, size: 18),
                      const SizedBox(width: 8),
                      const Text('Antrian Animasi',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.black87)),
                    ]),
                    const SizedBox(height: 12),
                    if (_antrian.isEmpty)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: Text(
                            'Belum ada mode yang ditambahkan.',
                            style: TextStyle(fontSize: 13, color: Colors.grey[400]),
                          ),
                        ),
                      )
                    else
                      ...List.generate(_antrian.length, (i) {
                        final item = _antrian[i];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: _kPrimaryLt,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 28, height: 28,
                                decoration: BoxDecoration(
                                  color: item['warna'] as Color,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(item['efek'], style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                                    Text('${item['target']} • ${item['durasi']}s',
                                        style: TextStyle(fontSize: 11, color: Colors.grey[500])),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.close, size: 18, color: Colors.redAccent),
                                onPressed: () => _hapusDariAntrian(i),
                              ),
                            ],
                          ),
                        );
                      }),
                  ],
                )),
              ],
            ),
          );
        },
      ),
    );
  }

  // ─── Helper: card container ───────────────────────────────
  Widget _buildKartu({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: _kPrimary.withValues(alpha: 0.08),
            blurRadius: 16, offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: child,
    );
  }

  // ─── Helper: label kecil ──────────────────────────────────
  Widget _buildLabel(String teks) {
    return Text(
      teks,
      style: const TextStyle(
        fontSize: 10, fontWeight: FontWeight.w800,
        color: Color(0xFF8888BB), letterSpacing: 1.4,
      ),
    );
  }

  // ─── Helper: dropdown styled ──────────────────────────────
  Widget _buildDropdown({
    IconData? prefixIcon,
    required int value,
    required List<DropdownMenuItem<int>> items,
    required ValueChanged<int?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      decoration: BoxDecoration(
        color: _kPrimaryLt,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          if (prefixIcon != null) ...[
            Icon(prefixIcon, color: _kPrimary, size: 16),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<int>(
                value: value,
                isExpanded: true,
                dropdownColor: Colors.white,
                icon: const Icon(Icons.keyboard_arrow_down_rounded, color: _kPrimary),
                style: const TextStyle(fontSize: 13, color: Colors.black87),
                items: items,
                onChanged: onChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// NixieColorWheel – color wheel bulat (tidak berubah)
// ═══════════════════════════════════════════════════════════════
class NixieColorWheel extends StatefulWidget {
  final int r, g, b;
  final Function(int, int, int) padaWarnaBerubah;

  const NixieColorWheel({
    super.key,
    required this.r,
    required this.g,
    required this.b,
    required this.padaWarnaBerubah,
  });

  @override
  State<NixieColorWheel> createState() => _NixieColorWheelState();
}

class _NixieColorWheelState extends State<NixieColorWheel> {
  Offset _posisiMarker = Offset.zero;
  bool _initialized = false;
  final double _radius = 110.0;

  void _hitungPosisiDariWarna(Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final hsv = HSVColor.fromColor(Color.fromARGB(255, widget.r, widget.g, widget.b));
    final angle = hsv.hue * math.pi / 180.0;
    final distance = hsv.saturation * _radius;
    _posisiMarker = Offset(
      center.dx + math.cos(angle) * distance,
      center.dy + math.sin(angle) * distance,
    );
    _initialized = true;
  }

  void _prosesSentuhan(Offset localPosition, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final offset = localPosition - center;
    double distance = offset.distance;
    if (distance > _radius) distance = _radius;
    double angle = math.atan2(offset.dy, offset.dx);
    double hue = angle * 180.0 / math.pi;
    if (hue < 0) hue += 360.0;
    double saturation = distance / _radius;
    final rgbColor = HSVColor.fromAHSV(1.0, hue, saturation, 1.0).toColor();
    setState(() {
      _posisiMarker =
          center + Offset(math.cos(angle) * distance, math.sin(angle) * distance);
    });
    widget.padaWarnaBerubah(rgbColor.red, rgbColor.green, rgbColor.blue);
  }

  @override
  Widget build(BuildContext context) {
    _initialized = false;
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, 240);
        if (!_initialized) _hitungPosisiDariWarna(size);
        return GestureDetector(
          onPanDown: (d) => _prosesSentuhan(d.localPosition, size),
          onPanUpdate: (d) => _prosesSentuhan(d.localPosition, size),
          child: CustomPaint(
            size: size,
            painter: ColorWheelPainter(
              radius: _radius,
              posisiMarker: _posisiMarker,
              warnaAktif: Color.fromARGB(255, widget.r, widget.g, widget.b),
            ),
          ),
        );
      },
    );
  }
}

class ColorWheelPainter extends CustomPainter {
  final double radius;
  final Offset posisiMarker;
  final Color warnaAktif;

  ColorWheelPainter({
    required this.radius,
    required this.posisiMarker,
    required this.warnaAktif,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final rect = Rect.fromCircle(center: center, radius: radius);

    // 1. Sweep gradient HSV
    final sweepPaint = Paint()
      ..shader = SweepGradient(colors: const [
        Color(0xFFFF0000), Color(0xFFFFFF00), Color(0xFF00FF00),
        Color(0xFF00FFFF), Color(0xFF0000FF), Color(0xFFFF00FF), Color(0xFFFF0000),
      ]).createShader(rect);
    canvas.drawCircle(center, radius, sweepPaint);

    // 2. Radial putih (saturasi)
    final satPaint = Paint()
      ..shader = RadialGradient(
        colors: [Colors.white, Colors.white.withValues(alpha: 0.0)],
        stops: const [0.0, 1.0],
      ).createShader(rect);
    canvas.drawCircle(center, radius, satPaint);

    // 3. Border tipis
    canvas.drawCircle(
      center, radius,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    // 4. Glow marker
    canvas.drawCircle(
      posisiMarker, 14,
      Paint()
        ..color = warnaAktif.withValues(alpha: 0.5)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );

    // 5. Marker isi + border putih
    canvas.drawCircle(posisiMarker, 9, Paint()..color = warnaAktif);
    canvas.drawCircle(
      posisiMarker, 9,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
  }

  @override
  bool shouldRepaint(covariant ColorWheelPainter old) =>
      old.posisiMarker != posisiMarker || old.warnaAktif != warnaAktif;
}
