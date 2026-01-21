import 'package:flutter/material.dart';
import '../api_service.dart';

class RegistryScreen extends StatefulWidget {
  const RegistryScreen({super.key});

  @override
  State<RegistryScreen> createState() => _RegistryScreenState();
}

class _RegistryScreenState extends State<RegistryScreen> {
  final ApiService _api = ApiService();
  List<dynamic> _devices = [];
  bool _isPaused = false;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchDevices();
  }

  Future<void> _fetchDevices() async {
    try {
      final data = await _api.getDevices();
      setState(() {
        _devices = data['devices'] ?? [];
        _isPaused = data['isPaused'] ?? false;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Device Registry")),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text("Error: $_error", style: const TextStyle(color: Colors.red)))
              : RefreshIndicator(
                  onRefresh: _fetchDevices,
                  child: Column(
                    children: [
                      _buildStatusHeader(),
                      Expanded(child: _buildDeviceList()),
                    ],
                  ),
                ),
    );
  }

  Widget _buildStatusHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: _isPaused ? Colors.red.withOpacity(0.1) : Colors.green.withOpacity(0.1),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _isPaused ? "⚠️ SYSTEM LOCKDOWN" : "✅ SYSTEM OPERATIONAL",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: _isPaused ? Colors.red : Colors.green,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _isPaused
                    ? "Registrations & Revocations Frozen"
                    : "Smart Contract Accepting Transactions",
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
          // Lockdown toggle could go here if we implemented it in API
        ],
      ),
    );
  }

  Widget _buildDeviceList() {
    if (_devices.isEmpty) {
      return const Center(child: Text("No devices found in registry."));
    }

    return ListView.builder(
      itemCount: _devices.length,
      padding: const EdgeInsets.all(16),
      itemBuilder: (context, index) {
        final device = _devices[index];
        final isRevoked = device['isRevoked'] ?? false;
        
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(
              side: BorderSide(
                  color: isRevoked ? Colors.red.withOpacity(0.5) : Colors.green.withOpacity(0.5),
                  width: 1),
              borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            leading: Icon(
              isRevoked ? Icons.block : Icons.check_circle,
              color: isRevoked ? Colors.red : Colors.green,
              size: 32,
            ),
            title: Text(device['manufacturer'] ?? "Unknown Device",
                style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text("ID: ${device['deviceId']}",
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 12)),
                Text("Reg: ${device['registeredAt']}",
                    style: const TextStyle(fontSize: 10, color: Colors.grey)),
              ],
            ),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: isRevoked ? Colors.red : Colors.green,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                isRevoked ? "REVOKED" : "ACTIVE",
                style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        );
      },
    );
  }
}
