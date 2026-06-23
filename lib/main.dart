import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'services/esp_api_service.dart';
import 'services/esp_websocket_service.dart';
import 'screens/home_screen.dart';
import 'screens/control_screen.dart';
import 'screens/alarm_screen.dart';
import 'screens/preset_screen.dart';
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
        primaryColor: const Color(0xFF00E5FF), // Cyan Neon
        scaffoldBackgroundColor: const Color(0xFF080616), // Deep Dark Space Blue
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF00E5FF),
          secondary: Color(0xFF9035FF), // Purple Cyber
          surface: Color(0xFF151233), // Glass dark card base
          background: Color(0xFF080616),
        ),
        useMaterial3: true,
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
    // List halaman berdasarkan indeks navigasi bawah
    final List<Widget> halaman = [
      HomeScreen(
        websocketService: _websocketService,
        espIp: _espIp,
        onIpSaved: _simpanIpBaru,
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
      ),
      AboutScreen(),
      PresetScreen(
        apiService: _apiService,
        websocketService: _websocketService,
      ),
    ];

    return Scaffold(
      appBar: null, // Sembunyikan AppBar standar karena kita memakai HeaderPillWidget melayang
      body: Stack(
        children: [
          // Content screen digeser ke bawah agar tidak tertutup header pill, dan beri padding bawah agar tidak tertutup navigasi melayang
          Padding(
            padding: const EdgeInsets.only(top: 72.0),
            child: halaman[_currentIndex],
          ),
          // Header Pill melayang di atas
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
            child: CyberNavigationBar(
              currentIndex: _currentIndex,
              onTap: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
            ),
          ),
        ],
      ),
    );
  }
}


