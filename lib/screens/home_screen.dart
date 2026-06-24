import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../services/esp_websocket_service.dart';

// ─── Konstanta Tema ─────────────────────────────────────────────────────────
const Color _hkPrimary   = Color(0xFF00E5FF);
const Color _hkSecondary = Color(0xFF9035FF);
const Color _hkBg        = Color(0xFF080616);
const Color _hkCard      = Color(0xFF151233);
const Color _hkSubtle    = Color(0xFF8E9BB4);

class HomeScreen extends StatefulWidget {
  final EspWebsocketService websocketService;

  const HomeScreen({
    super.key,
    required this.websocketService,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Map<String, dynamic> _statusData = {};
  bool _isPanelOpen = false;

  // ── Color picker state ────────────────────────────────────
  int _r = 255, _g = 255, _b = 255; // putih = marker di tengah
  int _efekTerpilih   = 0;
  int _targetTerpilih = 0;
  int _durasi         = 10;
  bool _livePreview   = false;
  final List<String> _daftarEfek = [
    'Static (Solid Color)', 'Blink', 'Breath', 'Rainbow', 'Chase',
  ];

  List<String> _uraiDigitJam(String jamStr) {
    final bersih = jamStr.replaceAll(' ', '');
    final bagian = bersih.split(':');
    if (bagian.length < 3) return ['-', '-', '-', '-', '-', '-'];
    final h = bagian[0].padLeft(2, '0');
    final m = bagian[1].padLeft(2, '0');
    final s = bagian[2].padLeft(2, '0');
    return [h[0], h[1], m[0], m[1], s[0], s[1]];
  }

  String get _hexStr =>
      '#${_r.toRadixString(16).padLeft(2, '0')}${_g.toRadixString(16).padLeft(2, '0')}${_b.toRadixString(16).padLeft(2, '0')}'.toUpperCase();

  Color get _warnaAktif => Color.fromARGB(255, _r, _g, _b);

  void _padaWarnaBerubah(int r, int g, int b) {
    setState(() { _r = r; _g = g; _b = b; });
    if (_livePreview) {
      widget.websocketService.kirimWarnaJamRealtime(
        '#${r.toRadixString(16).padLeft(2, '0')}${g.toRadixString(16).padLeft(2, '0')}${b.toRadixString(16).padLeft(2, '0')}',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Map<String, dynamic>>(
      stream: widget.websocketService.statusStream,
      builder: (context, snapshot) {
        if (snapshot.hasData) _statusData = snapshot.data!;

        final terhubung = widget.websocketService.apakahTerhubung;
        final jam      = _statusData['jam']     ?? '-- : -- : --';
        final tanggal  = _statusData['tanggal'] ?? 'Memuat...';
        final digitJam = _uraiDigitJam(jam);

        return Scaffold(
          backgroundColor: _hkBg,
          body: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [





                // ── COLOR PICKER WHEEL ────────────────────────────
                _buildKartu(child: Column(children: [
                  const SizedBox(height: 8),
                  _HomeColorWheel(r: _r, g: _g, b: _b, padaWarnaBerubah: _padaWarnaBerubah),
                  const SizedBox(height: 16),
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Container(
                      width: 36, height: 36,
                      decoration: BoxDecoration(
                        color: _warnaAktif,
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: [BoxShadow(color: _warnaAktif.withOpacity(0.4), blurRadius: 10, spreadRadius: 2)],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(_hexStr,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: _hkPrimary, fontFamily: 'monospace')),
                      const Text('RGB Active Color', style: TextStyle(fontSize: 11, color: _hkSubtle)),
                    ]),
                  ]),
                  const SizedBox(height: 12),
                ])),
                const SizedBox(height: 16),

                // ── MODE & EFEK ───────────────────────────────────
                _buildKartu(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    const Row(children: [
                      Icon(Icons.tune_rounded, color: _hkPrimary, size: 18),
                      SizedBox(width: 8),
                      Text('Mode & Efek',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
                    ]),
                    GestureDetector(
                      onTap: () => setState(() => _livePreview = !_livePreview),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: _livePreview ? _hkPrimary.withOpacity(0.2) : const Color(0xFF0A091A),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: _livePreview ? _hkPrimary : const Color(0xFF2A2850)),
                        ),
                        child: Text(
                          _livePreview ? 'LIVE: ON' : 'LIVE: OFF',
                          style: TextStyle(
                            fontSize: 9, fontWeight: FontWeight.w800,
                            color: _livePreview ? _hkPrimary : _hkSubtle, letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 14),

                  _buildLabel('PILIH ANIMASI'),
                  const SizedBox(height: 6),
                  _buildDropdown(
                    prefixIcon: Icons.animation,
                    value: _efekTerpilih,
                    items: List.generate(_daftarEfek.length,
                        (i) => DropdownMenuItem(value: i, child: Text(_daftarEfek[i]))),
                    onChanged: (v) => setState(() => _efekTerpilih = v ?? 0),
                  ),
                  const SizedBox(height: 14),

                  _buildLabel('TARGET TAMPILAN'),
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

                  _buildLabel('DURASI (S)'),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0A091A),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFF2A2850)),
                    ),
                    child: Row(children: [
                      Expanded(
                        child: Slider(
                          value: _durasi.toDouble(),
                          min: 1, max: 60,
                          activeColor: _hkPrimary,
                          inactiveColor: const Color(0xFF2A2850),
                          onChanged: (v) => setState(() => _durasi = v.toInt()),
                        ),
                      ),
                      SizedBox(
                        width: 38,
                        child: Text('${_durasi}s',
                            style: const TextStyle(fontSize: 13, color: Colors.white, fontFamily: 'monospace')),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 14),

                  // Tombol Terapkan
                  SizedBox(
                    width: double.infinity, height: 50,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [_hkSecondary, _hkPrimary.withOpacity(0.8)]),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [BoxShadow(color: _hkPrimary.withOpacity(0.25), blurRadius: 12, offset: const Offset(0, 4))],
                      ),
                      child: ElevatedButton.icon(
                        onPressed: () {
                          final hex =
                              '#${_r.toRadixString(16).padLeft(2, '0')}${_g.toRadixString(16).padLeft(2, '0')}${_b.toRadixString(16).padLeft(2, '0')}';
                          widget.websocketService.kirimWarnaJamRealtime(hex);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent, shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        icon: const Icon(Icons.send_rounded, size: 18, color: Colors.white),
                        label: const Text('TERAPKAN KE JAM',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                ])),

              ],
            ),
          ),
        );
      },
    );
  }

  // ── Helpers ──────────────────────────────────────────────
  Widget _buildKartu({required Widget child}) => Container(
        decoration: BoxDecoration(
          color: _hkCard,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: _hkPrimary.withOpacity(0.15)),
          boxShadow: [BoxShadow(color: _hkPrimary.withOpacity(0.05), blurRadius: 16, offset: const Offset(0, 4))],
        ),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
        child: child,
      );

  Widget _buildLabel(String teks) => Text(teks,
      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: _hkPrimary, letterSpacing: 1.4));

  Widget _buildDropdown({
    IconData? prefixIcon,
    required int value,
    required List<DropdownMenuItem<int>> items,
    required ValueChanged<int?> onChanged,
  }) =>
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
        decoration: BoxDecoration(
          color: const Color(0xFF0A091A),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF2A2850)),
        ),
        child: Row(children: [
          if (prefixIcon != null) ...[
            Icon(prefixIcon, color: _hkPrimary, size: 16),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<int>(
                value: value,
                isExpanded: true,
                dropdownColor: _hkCard,
                borderRadius: BorderRadius.circular(12),
                icon: const Icon(Icons.keyboard_arrow_down_rounded, color: _hkPrimary),
                style: const TextStyle(fontSize: 13, color: Colors.white),
                items: items,
                onChanged: onChanged,
              ),
            ),
          ),
        ]),
      );


}

// ══════════════════════════════════════════════════════════════════════════════
// Color Wheel Widget (mandiri untuk HomeScreen)
// ══════════════════════════════════════════════════════════════════════════════
class _HomeColorWheel extends StatefulWidget {
  final int r, g, b;
  final Function(int, int, int) padaWarnaBerubah;

  const _HomeColorWheel({
    required this.r,
    required this.g,
    required this.b,
    required this.padaWarnaBerubah,
  });

  @override
  State<_HomeColorWheel> createState() => _HomeColorWheelState();
}

class _HomeColorWheelState extends State<_HomeColorWheel> {
  Offset _posisiMarker = Offset.zero;
  bool _initialized   = false;
  final double _radius = 110.0;

  void _hitungPosisiDariWarna(Size size) {
    final center   = Offset(size.width / 2, size.height / 2);
    final hsv      = HSVColor.fromColor(Color.fromARGB(255, widget.r, widget.g, widget.b));
    final angle    = hsv.hue * math.pi / 180.0;
    final distance = hsv.saturation * _radius;
    _posisiMarker  = Offset(center.dx + math.cos(angle) * distance, center.dy + math.sin(angle) * distance);
    _initialized   = true;
  }

  void _prosesSentuhan(Offset localPosition, Size size) {
    final center   = Offset(size.width / 2, size.height / 2);
    final offset   = localPosition - center;
    final distance = offset.distance.clamp(0.0, _radius);
    final angle    = math.atan2(offset.dy, offset.dx);
    double hue     = angle * 180.0 / math.pi;
    if (hue < 0) hue += 360.0;
    final rgbColor = HSVColor.fromAHSV(1.0, hue, distance / _radius, 1.0).toColor();
    setState(() {
      _posisiMarker = center + Offset(math.cos(angle) * distance, math.sin(angle) * distance);
    });
    widget.padaWarnaBerubah(rgbColor.red, rgbColor.green, rgbColor.blue);
  }

  @override
  Widget build(BuildContext context) {
    _initialized = false;
    return LayoutBuilder(builder: (context, constraints) {
      final size = Size(constraints.maxWidth, 240);
      if (!_initialized) _hitungPosisiDariWarna(size);
      return Container(
        color: _hkCard,
        child: GestureDetector(
          onPanDown:   (d) => _prosesSentuhan(d.localPosition, size),
          onPanUpdate: (d) => _prosesSentuhan(d.localPosition, size),
          child: CustomPaint(
            size: size,
            painter: _HomeWheelPainter(
              radius: _radius,
              posisiMarker: _posisiMarker,
              warnaAktif: Color.fromARGB(255, widget.r, widget.g, widget.b),
            ),
          ),
        ),
      );
    });
  }
}

class _HomeWheelPainter extends CustomPainter {
  final double radius;
  final Offset posisiMarker;
  final Color warnaAktif;

  _HomeWheelPainter({required this.radius, required this.posisiMarker, required this.warnaAktif});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final rect   = Rect.fromCircle(center: center, radius: radius);

    // Background dark
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), Paint()..color = _hkCard);

    // Sweep HSV
    canvas.drawCircle(center, radius, Paint()
      ..shader = const SweepGradient(colors: [
        Color(0xFFFF0000), Color(0xFFFFFF00), Color(0xFF00FF00),
        Color(0xFF00FFFF), Color(0xFF0000FF), Color(0xFFFF00FF), Color(0xFFFF0000),
      ]).createShader(rect));

    // Radial white (saturasi)
    canvas.drawCircle(center, radius, Paint()
      ..shader = RadialGradient(
        colors: [Colors.white, Colors.white.withOpacity(0)],
      ).createShader(rect));

    // Border
    canvas.drawCircle(center, radius, Paint()
      ..color = Colors.white.withOpacity(0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2);

    // Glow marker
    canvas.drawCircle(posisiMarker, 14, Paint()
      ..color = warnaAktif.withOpacity(0.5)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10));

    // Marker
    canvas.drawCircle(posisiMarker, 9, Paint()..color = warnaAktif);
    canvas.drawCircle(posisiMarker, 9, Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5);
  }

  @override
  bool shouldRepaint(covariant _HomeWheelPainter old) =>
      old.posisiMarker != posisiMarker || old.warnaAktif != warnaAktif;
}
