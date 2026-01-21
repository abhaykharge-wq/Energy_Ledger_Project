import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:device_info_plus/device_info_plus.dart';
import 'dart:io';

class ApiService {
  // UPDATED: Using your local IP for physical device connection
  static const String baseUrl = "http://192.168.0.25:3000"; 
  
  static String? _manualDeviceId;

  Future<Map<String, dynamic>> registerDevice(String manualId, String manufacturer) async {
    _manualDeviceId = manualId;

    final response = await http.post(
      Uri.parse('$baseUrl/register'),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "deviceId": manualId,
        "manufacturer": manufacturer, 
      }),
    );
    return _processResponse(response);
  }

  // Updated to allow checking ANY device ID, not just current one
  Future<Map<String, dynamic>> verifyDevice({String? deviceIdToCheck}) async {
    // If no ID provided, default to current device ID
    String deviceId = deviceIdToCheck ?? await _getDeviceId();
    
    final response = await http.post(
      Uri.parse('$baseUrl/verify'),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "deviceId": deviceId,
      }),
    );
    return _processResponse(response);
  }

  Future<Map<String, dynamic>> simulateAttack({required String type, String? fakeId}) async {
    String deviceId = await _getDeviceId();
    String reason = "Unknown Type";
    String payloadId = deviceId; 

    if (type == "FAKE_DEVICE") {
      reason = "Unauthorized Device Signature";
      payloadId = fakeId ?? "FAKE_ID_12345";
    } else if (type == "CLONING") {
      reason = "Cloned Device Detected";
    }

    final response = await http.post(
      Uri.parse('$baseUrl/simulate-attack'),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "deviceId": payloadId,
        "reason": reason,
      }),
    );
    return _processResponse(response);
  }

  Future<List<dynamic>> getLogs() async {
    final response = await http.get(Uri.parse('$baseUrl/logs'));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Failed to load logs");
    }
  }

  Future<Map<String, dynamic>> getDevices() async {
    final response = await http.get(Uri.parse('$baseUrl/devices'));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Failed to load devices");
    }
  }

  Future<Map<String, dynamic>> revokeDevice(String deviceId) async {
    final response = await http.post(
      Uri.parse('$baseUrl/revoke'),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "deviceId": deviceId,
      }),
    );
    return _processResponse(response);
  }

  Future<String> _getDeviceId() async {
    if (_manualDeviceId != null && _manualDeviceId!.isNotEmpty) {
      return _manualDeviceId!;
    }

    DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
    if (Platform.isAndroid) {
      AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
      return androidInfo.id; 
    }
    return "UNKNOWN_DEVICE";
  }

  Map<String, dynamic> _processResponse(http.Response response) {
    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      try {
        final err = jsonDecode(response.body);
        throw Exception(err['error'] ?? "Unknown Error");
      } catch (e) {
        throw Exception("Server Error: ${response.statusCode}");
      }
    }
  }
}
