import 'package:flutter/material.dart';
import '../api_service.dart';

class AttackScreen extends StatefulWidget {
  const AttackScreen({super.key});

  @override
  State<AttackScreen> createState() => _AttackScreenState();
}

class _AttackScreenState extends State<AttackScreen> {
  final ApiService _api = ApiService();
  final TextEditingController _fakeIdController = TextEditingController();
  String _log = "";

  void _addLog(String msg) {
    setState(() {
      _log = "${DateTime.now().toIso8601String().split('T')[1].split('.')[0]}: $msg\n$_log";
    });
  }

  Future<void> _simulate(String type) async {
    String? fakeId;
    if (type == "FAKE_DEVICE") {
      fakeId = _fakeIdController.text.trim();
      if (fakeId.isEmpty) {
        _addLog("Error: Enter a Fake Device Signature first.");
        return;
      }
    }
  
    _addLog("Simulating $type...");
    try {
      final res = await _api.simulateAttack(type: type, fakeId: fakeId);
      _addLog("Result: ${res.toString()}");
    } catch (e) {
      _addLog("Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Cyber-Attack Simulation")),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text("Simulate Attacks against the Registry",
                    style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                TextField(
                  controller: _fakeIdController,
                  decoration: const InputDecoration(
                    labelText: "Spoofed Device Signature",
                    hintText: "Enter an unregistered ID (e.g. FAKE-1)",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: () => _simulate("FAKE_DEVICE"),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
                  child: const Text("Attempt Access (Fake Signature)", style: TextStyle(color: Colors.white)),
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: () => _simulate("CLONING"),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                  child: const Text("Simulate Device Cloning", style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ),
          const Divider(),
          const Padding(
            padding: EdgeInsets.all(8.0),
            child: Text("Console Output:", style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          Expanded(
            child: Container(
              width: double.infinity,
              color: Colors.black87,
              padding: const EdgeInsets.all(8.0),
              child: SingleChildScrollView(
                child: Text(_log, style: const TextStyle(color: Colors.greenAccent, fontFamily: 'Courier')),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
