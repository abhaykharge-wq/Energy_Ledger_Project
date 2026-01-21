import 'package:flutter/material.dart';
import 'dart:async';
import '../api_service.dart';
import 'register_screen.dart';
import 'verify_screen.dart';
import 'attack_screen.dart';
import 'logs_screen.dart';
import 'registry_screen.dart';
import 'revoke_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _api = ApiService();
  List<dynamic> _recentLogs = [];
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTicker();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTicker() {
    _fetchLogs(); // Initial fetch
    _timer = Timer.periodic(const Duration(seconds: 5), (timer) {
      _fetchLogs();
    });
  }

  Future<void> _fetchLogs() async {
    try {
      final logs = await _api.getLogs();
      if (mounted) {
        setState(() {
          // Take only top 3 for ticker
          _recentLogs = logs.take(3).toList();
        });
      }
    } catch (e) {
      // Silent error for ticker
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Secure IoT Dashboard")),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.1, // Adjust to fit more items
                children: [
                  _buildCard(
                    context,
                    title: "Register Device",
                    icon: Icons.add_circle_outline,
                    color: Colors.blueAccent,
                    onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const RegisterScreen())),
                  ),
                  _buildCard(
                    context,
                    title: "Verify Device",
                    icon: Icons.verified_user_outlined,
                    color: Colors.green,
                    onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const VerifyScreen())),
                  ),
                  _buildCard(
                    context,
                    title: "Attack Sim",
                    icon: Icons.warning_amber_rounded,
                    color: Colors.orangeAccent,
                    onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const AttackScreen())),
                  ),
                  _buildCard(
                    context,
                    title: "Audit Logs",
                    icon: Icons.history_edu,
                    color: Colors.purpleAccent,
                    onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const LogsScreen())),
                  ),
                  _buildCard(
                    context,
                    title: "All Devices",
                    icon: Icons.list_alt,
                    color: Colors.teal,
                    onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const RegistryScreen())),
                  ),
                  _buildCard(
                    context,
                    title: "Revoke Access",
                    icon: Icons.block,
                    color: Colors.redAccent,
                    onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const RevokeScreen())),
                  ),
                ],
              ),
            ),
          ),
          
          // LIVE TICKER SECTION
          Container(
            padding: const EdgeInsets.all(12),
            color: Colors.black87,
            width: double.infinity,
            height: 140, // Fixed height for ticker
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "⚡ LIVE BLOCKCHAIN ACTIVITY",
                  style: TextStyle(
                      color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: _recentLogs.isEmpty
                      ? const Text("Waiting for blocks...",
                          style: TextStyle(color: Colors.white30, fontSize: 12))
                      : ListView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _recentLogs.length,
                          itemBuilder: (context, index) {
                            final log = _recentLogs[index];
                            final isSuccess = log['reason'].toString().contains("Success") ||
                                              log['reason'].toString().contains("Authorized");
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 4.0),
                              child: Row(
                                children: [
                                  Icon(
                                    isSuccess ? Icons.check : Icons.warning,
                                    size: 12,
                                    color: isSuccess ? Colors.greenAccent : Colors.redAccent,
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      log['reason'],
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                          color: isSuccess ? Colors.greenAccent : Colors.redAccent,
                                          fontSize: 12,
                                          fontFamily: 'monospace'),
                                    ),
                                  ),
                                  Text(
                                    log['timestamp'].toString().split(' ')[1], // show time only
                                    style: const TextStyle(color: Colors.grey, fontSize: 10),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(BuildContext context,
      {required String title,
      required IconData icon,
      required Color color,
      required VoidCallback onTap}) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: color),
            const SizedBox(height: 12),
             Text(title,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
