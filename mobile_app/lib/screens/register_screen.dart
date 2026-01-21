import 'package:flutter/material.dart';
import '../api_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

  final _deviceIdController = TextEditingController();
  final ApiService _api = ApiService();
  bool _isLoading = false;
  String? _statusMessage;

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true;
      _statusMessage = null;
    });

    try {
      // User inputs ID only, Type is automatic
      final res = await _api.registerDevice(_deviceIdController.text, "IoT Device (Manual)");
      setState(() {
        _statusMessage = "Success! Tx: ${res['txHash']}";
      });
    } catch (e) {
      setState(() {
        _statusMessage = "Error: $e";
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
      appBar: AppBar(title: const Text("Register Device")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Text(
                "Enter a Unique Device Signature to register on the Blockchain.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey[600]),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _deviceIdController,
                decoration: const InputDecoration(
                  labelText: "Device Signature (UUID)",
                  hintText: "e.g. SENSOR_X-99",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.fingerprint),
                ),
                validator: (v) => v!.isEmpty ? "Required" : null,
              ),
              const SizedBox(height: 20),
              _isLoading
                  ? const CircularProgressIndicator()
                  : ElevatedButton(
                      onPressed: _register,
                      child: const Text("Register on Blockchain"),
                    ),
              if (_statusMessage != null) ...[
                const SizedBox(height: 20),
                Text(_statusMessage!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: _statusMessage!.startsWith("Error")
                            ? Colors.red
                            : Colors.green))
              ]
            ],
          ),
        ),
      ),
    );
  }
}
