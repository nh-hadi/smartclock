import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'services/esp_api_service.dart';
import 'services/esp_websocket_service.dart';
import 'screens/home_screen.dart';
import 'screens/control_screen.dart';
import 'screens/alarm_screen.dart';
import 'screens/setting_screen.dart';
import 'screens/about_screen.dart';
import 'widgets/header_pill.dart';
import 'widgets/cyber_navigation_bar.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SmartClockApp());
}

class SmartClockApp extends StatelessWidget {
  const SmartClockApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Nixie Clock Pro',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        // ── Palet Warna Utama ──────────────────────────────────────
        colorScheme: const ColorScheme.dark(
          primary:      Color(0xFF00E5FF), // Cyan Neon
          onPrimary:    Colors.black,
          secondary:    Color(0xFF9035FF), // Purple Cyber
          onSecondary:  Colors.white,
          surface:      Color(0xFF151233), // Glass dark card base
          onSurface:    Colors.white,
          background:   Color(0xFF080616), // Deep Dark Space Blue
          onBackground: Colors.white,
          error:        Color(0xFFCF6679),
          onError:      Colors.black,
        ),
        scaffoldBackgroundColor: const Color(0xFF080616),

        // ── Card ───────────────────────────────────────────────────
        cardTheme: CardThemeData(
          color: const Color(0xFF151233),
          elevation: 4,
          shadowColor: Colors.black54,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: const Color(0xFF00E5FF).withOpacity(0.12)),
          ),
        ),

        // ── Dialog (AlertDialog) ───────────────────────────────────
        dialogTheme: DialogThemeData(
          backgroundColor: const Color(0xFF151233),
          titleTextStyle: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold),
          contentTextStyle: const TextStyle(color: Color(0xFF8E9BB4), fontSize: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: const Color(0xFF00E5FF).withOpacity(0.18)),
          ),
        ),

        // ── Input Field / TextField ────────────────────────────────
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF0A091A),
          labelStyle: const TextStyle(color: Color(0xFF8E9BB4)),
          hintStyle: const TextStyle(color: Color(0xFF8E9BB4)),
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
            borderSide: const BorderSide(color: Color(0xFF00E5FF), width: 1.5),
          ),
        ),

        // ── DropdownMenu / DropdownButton ──────────────────────────
        dropdownMenuTheme: DropdownMenuThemeData(
          menuStyle: MenuStyle(
            backgroundColor: MaterialStateProperty.all(const Color(0xFF151233)),
            shape: MaterialStateProperty.all(
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          inputDecorationTheme: const InputDecorationTheme(
            fillColor: Color(0xFF0A091A),
          ),
        ),

        // ── Switch ────────────────────────────────────────────────
        switchTheme: SwitchThemeData(
          thumbColor: MaterialStateProperty.resolveWith((states) {
            if (states.contains(MaterialState.selected)) return const Color(0xFF00E5FF);
            return const Color(0xFF5A5A7A);
          }),
          trackColor: MaterialStateProperty.resolveWith((states) {
            if (states.contains(MaterialState.selected)) return const Color(0xFF00E5FF).withOpacity(0.3);
            return const Color(0xFF2A2850);
          }),
        ),

        // ── Tombol Teks & Elevated ─────────────────────────────────
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(foregroundColor: const Color(0xFF00E5FF)),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF00E5FF),
            foregroundColor: Colors.black,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),

        // ── SnackBar ───────────────────────────────────────────────
        snackBarTheme: const SnackBarThemeData(
          backgroundColor: Color(0xFF1E1C3A),
          contentTextStyle: TextStyle(color: Colors.white),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
          behavior: SnackBarBehavior.floating,
        ),

        // ── Divider ────────────────────────────────────────────────
        dividerTheme: const DividerThemeData(
          color: Color(0xFF2A2850),
          thickness: 1,
        ),

        // ── ListTile ───────────────────────────────────────────────
        listTileTheme: const ListTileThemeData(
          iconColor: Color(0xFF00E5FF),
          textColor: Colors.white,
        ),

        // ── Icon ───────────────────────────────────────────────────
        iconTheme: const IconThemeData(color: Color(0xFF00E5FF)),
      ),
      home: const MainLayout(),
    );
  }
}

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _currentIndex = 0;
  String _espIp = '192.168.4.1'; // IP default (ESP Access Point Mode)
  bool _terhubung = false;
  Map<String, dynamic> _statusData = {};

  late EspApiService _apiService;
  late EspWebsocketService _websocketService;
  StreamSubscription? _statusSubscription;

  @override
  void initState() {
    super.initState();
    // Inisialisasi awal layanan dengan IP default
    _apiService = EspApiService(ipAddress: _espIp);
    _websocketService = EspWebsocketService(ipAddress: _espIp);
    
    _websocketService.padaPerubahanKoneksi = (status) {
      if (mounted) {
        setState(() {
          _terhubung = status;
        });
      }
    };

    _statusSubscription = _websocketService.statusStream.listen((data) {
      if (mounted) {
        setState(() {
          _statusData = data;
        });
      }
    });

    _muatIpTersimpan();
  }

  Future<void> _muatIpTersimpan() async {
    final prefs = await SharedPreferences.getInstance();
    final savedIp = prefs.getString('esp_ip') ?? '192.168.4.1';
    
    setState(() {
      _espIp = savedIp;
      _apiService.perbaruiIp(savedIp);
      _websocketService.perbaruiIp(savedIp);
    });

    // Jalankan koneksi WebSocket secara asinkron
    _websocketService.hubungkan();
  }

  Future<void> _simpanIpBaru(String ipBaru) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('esp_ip', ipBaru);
    
    setState(() {
      _espIp = ipBaru;
      _apiService.perbaruiIp(ipBaru);
      _websocketService.perbaruiIp(ipBaru);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('IP ESP8266 diatur ke: $ipBaru'),
        backgroundColor: const Color(0xFF9035FF),
      ),
    );
  }

  @override
  void dispose() {
    _statusSubscription?.cancel();
    _websocketService.putuskan();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // List halaman berdasarkan indeks navigasi bawah (5 menu)
    final List<Widget> halaman = [
      HomeScreen(
        websocketService: _websocketService,
      ),
      ControlScreen(
        apiService: _apiService,
        websocketService: _websocketService,
      ),
      AlarmScreen(
        apiService: _apiService,
        websocketService: _websocketService,
      ),
      SettingScreen(
        apiService: _apiService,
        websocketService: _websocketService,
        onIpSaved: _simpanIpBaru,
      ),
      const AboutScreen(),
    ];

    // Hitung tinggi header secara dinamis mengikuti status bar HP
    final double statusBarHeight = MediaQuery.of(context).padding.top;
    // Header pill: 48 tinggi + 6 margin atas + 3 rainbow bar + 3 margin = ~60px
    // Tambah 8px buffer agar tidak terpotong
    final double headerHeight = statusBarHeight + 68.0;

    return Scaffold(
      appBar: null, // Sembunyikan AppBar standar karena kita memakai HeaderPillWidget melayang
      body: Stack(
        children: [
          // Content screen digeser ke bawah dinamis sesuai tinggi header + status bar
          Padding(
            padding: EdgeInsets.only(top: headerHeight),
            child: halaman[_currentIndex],
          ),
          // Header Pill melayang di atas — dibungkus SafeArea agar tidak tertutup notch
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: HeaderPillWidget(
                terhubung: _terhubung,
                statusData: _statusData,
              ),
            ),
          ),
          // Navigasi bawah Cyberpunk melayang di atas konten
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              top: false,
              child: CyberNavigationBar(
                currentIndex: _currentIndex,
                onTap: (index) {
                  setState(() {
                    _currentIndex = index;
                  });
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}


