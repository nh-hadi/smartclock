import 'package:flutter/material.dart';
import '../services/esp_websocket_service.dart';

class HomeScreen extends StatefulWidget {
  final EspWebsocketService websocketService;
  final String espIp;
  final Function(String) onIpSaved;

  const HomeScreen({
    super.key,
    required this.websocketService,
    required this.espIp,
    required this.onIpSaved,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _ipController = TextEditingController();
  Map<String, dynamic> _statusData = {};
  bool _isPanelOpen = false;

  @override
  void initState() {
    super.initState();
    _ipController.text = widget.espIp;
  }

  // Memisahkan digit jam dari format "HH : MM : SS"
  List<String> _uraiDigitJam(String jamStr) {
    String bersih = jamStr.replaceAll(' ', ''); // "HH:MM:SS"
    List<String> bagian = bersih.split(':');
    if (bagian.length < 3) return ['-', '-', '-', '-', '-', '-'];
    
    String h = bagian[0].padLeft(2, '0');
    String m = bagian[1].padLeft(2, '0');
    String s = bagian[2].padLeft(2, '0');
    
    return [h[0], h[1], m[0], m[1], s[0], s[1]];
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Map<String, dynamic>>(
      stream: widget.websocketService.statusStream,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          _statusData = snapshot.data!;
        }

        final terhubung = widget.websocketService.apakahTerhubung;
        final jam = _statusData['jam'] ?? '-- : -- : --';
        final tanggal = _statusData['tanggal'] ?? 'Memuat...';

        final digitJam = _uraiDigitJam(jam);


        return Scaffold(
          backgroundColor: const Color(0xFF080616),
          body: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // -------------------------------------------------------------
                // CONFIG IP BAR (Collapsible) - Tema Gelap Cyberpunk
                // -------------------------------------------------------------
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF151233),
                    borderRadius: BorderRadius.circular(16.0),
                    border: Border.all(color: const Color(0xFF00E5FF).withOpacity(0.15)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      )
                    ],
                  ),
                  child: Column(
                    children: [
                      ListTile(
                        dense: true,
                        leading: Icon(
                          terhubung ? Icons.link : Icons.link_off,
                          color: terhubung ? const Color(0xFF00E5FF) : Colors.grey,
                        ),
                        title: const Text(
                          'Koneksi IP ESP8266',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.white),
                        ),
                        subtitle: Text(
                          'Host: ${widget.espIp}',
                          style: const TextStyle(fontFamily: 'monospace', fontSize: 11, color: Colors.grey),
                        ),
                        trailing: IconButton(
                          icon: Icon(
                            _isPanelOpen ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                            color: const Color(0xFF00E5FF),
                            size: 20,
                          ),
                          onPressed: () {
                            setState(() {
                              _isPanelOpen = !_isPanelOpen;
                            });
                          },
                        ),
                      ),
                      if (_isPanelOpen)
                        Padding(
                          padding: const EdgeInsets.only(left: 12.0, right: 12.0, bottom: 12.0),
                          child: Row(
                            children: [
                              Expanded(
                                child: SizedBox(
                                  height: 40,
                                  child: TextField(
                                    controller: _ipController,
                                    decoration: InputDecoration(
                                      labelText: 'Alamat IP',
                                      labelStyle: const TextStyle(color: Colors.grey, fontSize: 12),
                                      filled: true,
                                      fillColor: const Color(0xFF0A091A),
                                      isDense: true,
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(8),
                                        borderSide: BorderSide.none,
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(8),
                                        borderSide: const BorderSide(color: Color(0xFF00E5FF), width: 1),
                                      ),
                                    ),
                                    style: const TextStyle(fontFamily: 'monospace', fontSize: 13, color: Colors.white),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              SizedBox(
                                height: 40,
                                child: ElevatedButton(
                                  onPressed: () {
                                    widget.onIpSaved(_ipController.text.trim());
                                    setState(() {
                                      _isPanelOpen = false;
                                    });
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF00E5FF),
                                    foregroundColor: Colors.black,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  child: const Text('Simpan', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // -------------------------------------------------------------
                // HERO NIXIE TUBES SIMULATION (Visual Tema Gelap Premium)
                // -------------------------------------------------------------
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 32.0, horizontal: 16.0),
                  decoration: BoxDecoration(
                    color: const Color(0xFF151233).withOpacity(0.4),
                    borderRadius: BorderRadius.circular(24.0),
                    border: Border.all(color: const Color(0xFF00E5FF).withOpacity(0.2), width: 1.0),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF9035FF).withOpacity(0.08),
                        blurRadius: 20,
                        spreadRadius: 2,
                      )
                    ],
                  ),
                  child: Column(
                    children: [
                      // Nixie Tube Grid Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buatTabungNixie(digitJam[0]),
                          const SizedBox(width: 4),
                          _buatTabungNixie(digitJam[1]),
                          _buatPemisahNixie(),
                          _buatTabungNixie(digitJam[2]),
                          const SizedBox(width: 4),
                          _buatTabungNixie(digitJam[3]),
                          _buatPemisahNixie(),
                          _buatTabungNixie(digitJam[4]),
                          const SizedBox(width: 4),
                          _buatTabungNixie(digitJam[5]),
                        ],
                      ),
                      const SizedBox(height: 24),
                      // Tanggal
                      Text(
                        tanggal.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 13.0,
                          color: Color(0xFF8E9BB4),
                          fontWeight: FontWeight.w800,
                          letterSpacing: 2.0,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        );
      },
    );
  }

  // Pembuat Widget Tabung Nixie (Desain Premium Tema Gelap Cyberpunk)
  Widget _buatTabungNixie(String digit) {
    return Container(
      width: 42,
      height: 76,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF0F0D2E),
            const Color(0xFF151233).withOpacity(0.6),
            const Color(0xFF0C0A21),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFF5722).withOpacity(0.35), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFF5722).withOpacity(0.15),
            blurRadius: 10,
            spreadRadius: 1,
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 6,
            offset: const Offset(2, 4),
          )
        ],
      ),
      child: Center(
        child: Text(
          digit,
          style: const TextStyle(
            fontSize: 42.0,
            fontWeight: FontWeight.w900,
            fontFamily: 'monospace',
            color: Color(0xFFFF5722),
            shadows: [
              Shadow(
                color: Color(0xFFFF5722),
                blurRadius: 10.0,
              ),
              Shadow(
                color: Color(0xFFFF7D47),
                blurRadius: 18.0,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buatPemisahNixie() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 5,
            height: 5,
            decoration: const BoxDecoration(
              color: Color(0xFFFF5722),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: Color(0xFFFF5722), blurRadius: 8, spreadRadius: 1),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: 5,
            height: 5,
            decoration: const BoxDecoration(
              color: Color(0xFFFF5722),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: Color(0xFFFF5722), blurRadius: 8, spreadRadius: 1),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

