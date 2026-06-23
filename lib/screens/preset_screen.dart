import 'package:flutter/material.dart';
import '../services/esp_api_service.dart';
import '../services/esp_websocket_service.dart';

class PresetScreen extends StatefulWidget {
  final EspApiService apiService;
  final EspWebsocketService websocketService;

  const PresetScreen({
    super.key,
    required this.apiService,
    required this.websocketService,
  });

  @override
  State<PresetScreen> createState() => _PresetScreenState();
}

class _PresetScreenState extends State<PresetScreen> {
  List<dynamic> _daftarPreset = [];
  List<String> _daftarEfek = [];
  bool _memuat = true;
  String _presetAktifId = '';
  int _presetSisaDurasi = 0;

  @override
  void initState() {
    super.initState();
    _muatData();
  }

  Future<void> _muatData() async {
    try {
      final presets = await widget.apiService.ambilDaftarPreset();
      final efek = await widget.apiService.ambilDaftarMode();
      if (mounted) {
        setState(() {
          _daftarPreset = presets;
          _daftarEfek = efek;
          _memuat = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _memuat = false;
        });
      }
    }
  }

  // Mengubah RGB ke Hex String
  String _keHex(int r, int g, int b) {
    return '#${r.toRadixString(16).padLeft(2, '0')}${g.toRadixString(16).padLeft(2, '0')}${b.toRadixString(16).padLeft(2, '0')}'.toUpperCase();
  }

  // Parse Hex String ke Color Widget
  Color _parseColorHex(String hex) {
    if (!hex.startsWith('#') || hex.length < 7) return Colors.grey;
    try {
      final val = int.parse(hex.substring(1, 7), radix: 16);
      return Color(0xFF000000 | val);
    } catch (_) {
      return Colors.grey;
    }
  }

  Future<void> _buatPresetBaru() async {
    if (_daftarEfek.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Daftar efek kosong atau belum termuat')),
      );
      return;
    }

    String namaPreset = 'Preset Baru';
    List<Map<String, dynamic>> steps = [];

    // Langkah awal bawaan
    steps.add({
      'seg_mode': 0,
      'seg_speed': 1000,
      'seg_color': '#00E5FF',
      'frm_mode': 0,
      'frm_speed': 1000,
      'frm_color': '#FF007F',
      'duration': 5,
    });

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF1E1E2F),
              title: const Text('Buat Preset Multi-Langkah', style: TextStyle(color: Color(0xFF00E5FF))),
              content: SizedBox(
                width: double.maxFinite,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        decoration: const InputDecoration(
                          labelText: 'Nama Preset',
                          labelStyle: TextStyle(color: Colors.grey),
                          focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFFFF5722))),
                        ),
                        controller: TextEditingController(text: namaPreset),
                        onChanged: (v) => namaPreset = v,
                      ),
                      const SizedBox(height: 16),
                      const Divider(color: Colors.white24),
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: steps.length,
                        itemBuilder: (context, idx) {
                          final step = steps[idx];
                          return Card(
                            color: const Color(0xFF2E2E3F),
                            margin: const EdgeInsets.symmetric(vertical: 8),
                            child: Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Langkah ${idx + 1}',
                                        style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFFF5722)),
                                      ),
                                      if (steps.length > 1)
                                        IconButton(
                                          icon: const Icon(Icons.delete, color: Colors.redAccent, size: 20),
                                          onPressed: () {
                                            setDialogState(() {
                                              steps.removeAt(idx);
                                            });
                                          },
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  // Dropdown Efek Jam
                                  _buildDropdownDialog(
                                    label: 'Efek Segmen Jam',
                                    nilai: step['seg_mode'],
                                    padaBerubah: (v) {
                                      setDialogState(() => step['seg_mode'] = v);
                                    },
                                  ),
                                  // Warna Jam
                                  _buildWarnaPickerSimpel(
                                    hexWarna: step['seg_color'],
                                    padaBerubah: (hex) {
                                      setDialogState(() => step['seg_color'] = hex);
                                    },
                                  ),
                                  const SizedBox(height: 12),
                                  // Dropdown Efek Frame
                                  _buildDropdownDialog(
                                    label: 'Efek Frame Background',
                                    nilai: step['frm_mode'],
                                    padaBerubah: (v) {
                                      setDialogState(() => step['frm_mode'] = v);
                                    },
                                  ),
                                  // Warna Frame
                                  _buildWarnaPickerSimpel(
                                    hexWarna: step['frm_color'],
                                    padaBerubah: (hex) {
                                      setDialogState(() => step['frm_color'] = hex);
                                    },
                                  ),
                                  const SizedBox(height: 12),
                                  // Durasi Langkah
                                  Row(
                                    children: [
                                      const Text('Durasi Langkah (dtk): '),
                                      Expanded(
                                        child: Slider(
                                          value: (step['duration'] as int).toDouble(),
                                          min: 1,
                                          max: 60,
                                          activeColor: const Color(0xFFFF5722),
                                          onChanged: (v) {
                                            setDialogState(() => step['duration'] = v.toInt());
                                          },
                                        ),
                                      ),
                                      Text('${step['duration']} s'),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 8),
                      TextButton.icon(
                        onPressed: () {
                          setDialogState(() {
                            steps.add({
                              'seg_mode': 0,
                              'seg_speed': 1000,
                              'seg_color': '#00E5FF',
                              'frm_mode': 0,
                              'frm_speed': 1000,
                              'frm_color': '#FF007F',
                              'duration': 5,
                            });
                          });
                        },
                        icon: const Icon(Icons.add, color: Color(0xFF00E5FF)),
                        label: const Text('Tambah Langkah Sequence', style: TextStyle(color: Color(0xFF00E5FF))),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Batal', style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final payload = {
                      'id': DateTime.now().millisecondsSinceEpoch.toString(),

                      'name': namaPreset,
                      'steps': steps,
                    };
                    Navigator.pop(context);
                    setState(() {
                      _memuat = true;
                    });
                    final sukses = await widget.apiService.simpanPreset(payload);
                    if (sukses) {
                      _muatData();
                    } else {
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Gagal menyimpan preset')),
                        );
                        setState(() {
                          _memuat = false;
                        });
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF5722)),
                  child: const Text('Simpan Preset', style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildDropdownDialog({required String label, required int nilai, required ValueChanged<int?> padaBerubah}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        DropdownButton<int>(
          value: nilai < _daftarEfek.length ? nilai : 0,
          isExpanded: true,
          dropdownColor: const Color(0xFF1E1E2F),
          items: List.generate(_daftarEfek.length, (idx) {
            return DropdownMenuItem<int>(
              value: idx,
              child: Text('${idx + 1}. ${_daftarEfek[idx]}', style: const TextStyle(fontSize: 13)),
            );
          }),
          onChanged: padaBerubah,
        ),
      ],
    );
  }

  Widget _buildWarnaPickerSimpel({required String hexWarna, required Function(String) padaBerubah}) {
    // Sediakan list warna preset simpel
    final List<String> warnaPresets = [
      '#FF0000', // Merah
      '#00FF00', // Hijau
      '#0000FF', // Biru
      '#00E5FF', // Cyan
      '#FF007F', // Pink
      '#FFFF00', // Kuning
      '#FF7C00', // Orange
      '#8B5CF6', // Purple
      '#FFFFFF'  // Putih
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 6),
        const Text('Warna', style: TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 6),
        Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: _parseColorHex(hexWarna),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white24),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: SizedBox(
                height: 36,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: warnaPresets.length,
                  itemBuilder: (context, idx) {
                    final colorHex = warnaPresets[idx];
                    return GestureDetector(
                      onTap: () => padaBerubah(colorHex),
                      child: Container(
                        width: 28,
                        height: 28,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                          color: _parseColorHex(colorHex),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: hexWarna == colorHex ? Colors.white : Colors.transparent,
                            width: 2,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _terapkanPreset(String id) async {
    final sukses = await widget.apiService.terapkanPreset(id);
    if (sukses) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Preset diterapkan secara real-time!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  Future<void> _batalPreset() async {
    final sukses = await widget.apiService.kembalikanKeDefault();
    if (sukses) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Kembali ke visual konfigurasi bawaan.'),
            backgroundColor: Colors.blueGrey,
          ),
        );
      }
    }
  }

  Future<void> _hapusPreset(String id) async {
    setState(() {
      _memuat = true;
    });

    final sukses = await widget.apiService.hapusPreset(id);
    if (sukses) {
      _muatData();
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal menghapus preset')),
        );
        setState(() {
          _memuat = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF12121E),
      floatingActionButton: FloatingActionButton(
        onPressed: _buatPresetBaru,
        backgroundColor: const Color(0xFFFF5722),
        foregroundColor: Colors.white,
        child: const Icon(Icons.playlist_add, size: 28),
      ),
      body: StreamBuilder<Map<String, dynamic>>(
        stream: widget.websocketService.statusStream,
        builder: (context, wsSnapshot) {
          if (wsSnapshot.hasData) {
            final data = wsSnapshot.data!;
            _presetAktifId = data['preset_active_id'] ?? '';
            _presetSisaDurasi = data['preset_remain'] ?? 0;
          }

          return Column(
            children: [
              // HEADER BANNER JIKA ADA PRESET AKTIF
              if (_presetSisaDurasi > 0)
                Container(
                  color: const Color(0xFF170D38),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.play_circle_filled, color: Color(0xFF00E5FF)),
                          const SizedBox(width: 8),
                          Text(
                            'Preset Berjalan: $_presetSisaDurasi detik sisa',
                            style: const TextStyle(fontWeight: FontWeight.w500, color: Colors.white),
                          ),
                        ],
                      ),
                      TextButton(
                        onPressed: _batalPreset,
                        child: const Text('BATAL', style: TextStyle(color: Color(0xFFFF5722), fontWeight: FontWeight.bold)),
                      )
                    ],
                  ),
                ),

              Expanded(
                child: _memuat
                    ? const Center(
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFFF5722)),
                        ),
                      )
                    : _daftarPreset.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.palette_outlined, size: 64, color: Colors.grey[600]),
                                const SizedBox(height: 12),
                                Text(
                                  'Belum ada preset kustom',
                                  style: TextStyle(color: Colors.grey[500], fontSize: 16),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(16.0),
                            itemCount: _daftarPreset.length,
                            itemBuilder: (context, idx) {
                              final preset = _daftarPreset[idx];
                              final id = preset['id'] ?? '';
                              final name = preset['name'] ?? 'Preset';
                              final List<dynamic> steps = preset['steps'] ?? [];
                              final stepSatu = steps.isNotEmpty ? steps[0] : {};

                              final cJam = _parseColorHex(stepSatu['seg_color'] ?? '#00E5FF');
                              final cFrame = _parseColorHex(stepSatu['frm_color'] ?? '#FF007F');

                              return Card(
                                color: const Color(0xFF1E1E2F),
                                margin: const EdgeInsets.only(bottom: 12.0),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16.0),
                                  side: BorderSide(
                                    color: _presetAktifId == id
                                        ? const Color(0xFF00E5FF).withOpacity(0.5)
                                        : Colors.white.withOpacity(0.05),
                                    width: 1.5,
                                  ),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  name,
                                                  style: const TextStyle(
                                                    fontSize: 18.0,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  '${steps.length} Langkah Visual Sequence',
                                                  style: TextStyle(color: Colors.grey[400], fontSize: 12),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Row(
                                            children: [
                                              // Preview Lingkaran Warna
                                              Container(
                                                width: 16,
                                                height: 16,
                                                decoration: BoxDecoration(color: cJam, shape: BoxShape.circle),
                                              ),
                                              const SizedBox(width: 4),
                                              Container(
                                                width: 16,
                                                height: 16,
                                                decoration: BoxDecoration(color: cFrame, shape: BoxShape.circle),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 16),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.end,
                                        children: [
                                          IconButton(
                                            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                                            onPressed: () => _showDialogHapusPreset(id),
                                          ),
                                          const SizedBox(width: 8),
                                          ElevatedButton.icon(
                                            onPressed: () => _terapkanPreset(id),
                                            icon: const Icon(Icons.play_arrow, size: 18),
                                            label: const Text('TERAPKAN'),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: const Color(0xFF00E5FF),
                                              foregroundColor: Colors.black,
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(10),
                                              ),
                                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                            ),
                                          ),
                                        ],
                                      )
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showDialogHapusPreset(String id) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E1E2F),
          title: const Text('Hapus Preset'),
          content: const Text('Apakah Anda yakin ingin menghapus preset visual kustom ini?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _hapusPreset(id);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
              child: const Text('Hapus', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }
}
