import 'dart:convert';
import 'package:http/http.dart' as http;

class EspApiService {
  String _espIp;

  EspApiService({required String ipAddress}) : _espIp = ipAddress;

  // Memperbarui IP ESP8266 secara dinamis jika diubah di pengaturan
  void perbaruiIp(String ipBaru) {
    _espIp = ipBaru;
  }

  String get _baseUrl => 'http://$_espIp';

  // -------------------------------------------------------------
  // API ALARM
  // -------------------------------------------------------------

  // Mengambil daftar alarm dari ESP8266
  Future<List<dynamic>> ambilDaftarAlarm() async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/api/alarms'));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      throw Exception('Gagal memuat daftar alarm: ${response.statusCode}');
    } catch (e) {
      throw Exception('Gagal terhubung ke ESP8266: $e');
    }
  }

  // Menyimpan atau memperbarui alarm
  Future<bool> simpanAlarm(Map<String, dynamic> dataAlarm) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/api/alarms'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(dataAlarm),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // Menghapus alarm berdasarkan ID
  Future<bool> hapusAlarm(String id) async {
    try {
      final response = await http.delete(
        Uri.parse('$_baseUrl/api/alarms?id=$id'),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // Menghentikan dering alarm (buzzer) secara live
  Future<bool> hentikanAlarm() async {
    try {
      final response = await http.post(Uri.parse('$_baseUrl/api/alarms/stop'));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // -------------------------------------------------------------
  // API PRESET VISUAL
  // -------------------------------------------------------------

  // Mengambil daftar preset yang tersimpan
  Future<List<dynamic>> ambilDaftarPreset() async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/api/presets'));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      throw Exception('Gagal memuat preset: ${response.statusCode}');
    } catch (e) {
      throw Exception('Gagal terhubung ke ESP8266: $e');
    }
  }

  // Menyimpan preset visual baru
  Future<bool> simpanPreset(Map<String, dynamic> dataPreset) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/api/presets'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(dataPreset),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // Menghapus preset berdasarkan ID
  Future<bool> hapusPreset(String id) async {
    try {
      final response = await http.delete(
        Uri.parse('$_baseUrl/api/presets?id=$id'),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // Menerapkan preset tertentu
  Future<bool> terapkanPreset(String id) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/api/presets/apply?id=$id'),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // Membatalkan preset aktif dan kembali ke konfigurasi default
  Future<bool> kembalikanKeDefault() async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/api/presets/revert'),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // -------------------------------------------------------------
  // API KONFIGURASI WIFI & SISTEM
  // -------------------------------------------------------------

  // Mengambil daftar efek animasi WS2812FX dari ESP8266
  Future<List<String>> ambilDaftarMode() async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/modes'));
      if (response.statusCode == 200) {
        return response.body.split('|');
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  // Melakukan pemindaian Wi-Fi sekitar
  Future<Map<String, dynamic>> pindaiWifi() async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/api/scan'));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return {'status': 'error'};
    } catch (e) {
      return {'status': 'error', 'message': e.toString()};
    }
  }

  // Mengatur kredensial Wi-Fi AP (Hotspot Jam)
  Future<bool> aturWifiAp(String ssid, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/api/config/ap'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'ssid': ssid, 'pass': password}),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // Mengatur kredensial Wi-Fi STA (Koneksi ke Router Rumah)
  Future<bool> aturWifiSta(String ssid, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/api/config/sta'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'ssid': ssid, 'pass': password}),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // Mengirim perintah sistem (restart atau factory reset)
  Future<bool> perintahSistem(String cmd) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/api/system'),
        body: {'cmd': cmd},
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // Mengatur waktu jam RTC menggunakan waktu HP
  Future<bool> aturWaktuHP(Map<String, dynamic> dataWaktu) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/api/set_waktu'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(dataWaktu),
      );
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}

