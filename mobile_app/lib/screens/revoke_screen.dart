import 'package:flutter/material.dart';
import '../api_service.dart';

class RevokeScreen extends StatefulWidget {
  const RevokeScreen({super.key});

  @override
  State<RevokeScreen> createState() => _RevokeScreenState();
}

class _RevokeScreenState extends State<RevokeScreen> {
  final TextEditingController _idController = TextEditingController();
  final ApiService _api = ApiService();
  bool _isLoading = false;
  String? _statusMessage;
  bool _isError = false;

  Future<void> _revokeDevice() async {
    final id = _idController.text.trim();
    if (id.isEmpty) {
      setState(() {
        _statusMessage = "Please enter a Device ID";
        _isError = true;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _statusMessage = "Processing revocation on Blockchain...";
      _isError = false;
    });

    try {
      final res = await _api.revokeDevice(id);
      setState(() {
        _isLoading = false;
        if (res['error'] != null) {
          _statusMessage = "Error: ${res['error']}";
          _isError = true;
        } else {
          _statusMessage = "SUCCESS: Device Permanently Revoked.\nTx: ${res['txHash']}";
          _isError = false;
        }
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _statusMessage = "Connection Error: $e";
        _isError = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Revoke Device")),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.block, size: 80, color: Colors.redAccent),
            const SizedBox(height: 20),
            const Text(
              "Permanently Ban Device",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              "This action creates an irreversible record on the blockchain. The device will no longer pass verification.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 30),
            TextField(
              controller: _idController,
              decoration: const InputDecoration(
                labelText: "Device ID to Revoke",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.qr_code),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(16),
              ),
              onPressed: _isLoading ? null : _revokeDevice,
              child: _isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("EXECUTE REVOCATION"),
            ),
            if (_statusMessage != null) ...[
              const SizedBox(height: 30),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _isError ? Colors.red.withOpacity(0.1) : Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: _isError ? Colors.red : Colors.green),
                ),
                child: Text(
                  _statusMessage!,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _isError ? Colors.red : Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ]
          ],
        ),
      ),
    );
  }
}
