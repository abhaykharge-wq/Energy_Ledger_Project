import 'package:flutter/material.dart';
import '../api_service.dart';

class VerifyScreen extends StatefulWidget {
  const VerifyScreen({super.key});

  @override
  State<VerifyScreen> createState() => _VerifyScreenState();
}

class _VerifyScreenState extends State<VerifyScreen> {
  final ApiService _api = ApiService();
  final _idController = TextEditingController(); // Controller for manual input
  bool _isLoading = false;
  bool? _isVerified;
  String? _error;

  Future<void> _verify() async {
    if (_idController.text.isEmpty) {
      setState(() {
        _error = "Please enter a Device Signature";
        _isVerified = null;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
      _isVerified = null;
    });

    try {
      final res = await _api.verifyDevice(deviceIdToCheck: _idController.text);
      setState(() {
        _isVerified = res['isVerified'];
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Verify Device Identity")),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.perm_device_information, size: 80, color: Colors.blueGrey),
              const SizedBox(height: 20),
              const Text("Check Device Status",
                  textAlign: TextAlign.center, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              const Text("Enter a Device Signature to verify its existence in the blockchain registry.",
                  textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
              const SizedBox(height: 30),
              
              TextField(
                controller: _idController,
                decoration: const InputDecoration(
                  labelText: "Device Signature",
                  hintText: "e.g. SIG-ALPHA-001",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.qr_code_scanner),
                ),
              ),
              const SizedBox(height: 20),

              _isLoading
                  ? const CircularProgressIndicator()
                  : ElevatedButton.icon(
                      onPressed: _verify,
                      icon: const Icon(Icons.check_circle),
                      label: const Text("Check Status"),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                      ),
                    ),
              const SizedBox(height: 30),
              if (_isVerified != null)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _isVerified! ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: _isVerified! ? Colors.green : Colors.red),
                  ),
                  child: Column(
                    children: [
                      Icon(_isVerified! ? Icons.check_circle : Icons.cancel,
                          color: _isVerified! ? Colors.green : Colors.red, size: 50),
                      const SizedBox(height: 10),
                      Text(
                        _isVerified! ? "Device is Verified!" : "Device UNSAFE / Unknown",
                        style: TextStyle(
                            fontSize: 18, 
                            fontWeight: FontWeight.bold,
                            color: _isVerified! ? Colors.green : Colors.red
                        ),
                      )
                    ],
                  ),
                ),
              if (_error != null)
                Text(_error!, style: const TextStyle(color: Colors.red)),
            ],
          ),
        ),
      ),
    );
  }
}
