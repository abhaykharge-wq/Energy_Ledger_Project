import 'package:flutter/material.dart';
import '../api_service.dart';

class LogsScreen extends StatefulWidget {
  const LogsScreen({super.key});

  @override
  State<LogsScreen> createState() => _LogsScreenState();
}

class _LogsScreenState extends State<LogsScreen> {
  final ApiService _api = ApiService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Immutable Audit Trail")),
      body: FutureBuilder<List<dynamic>>(
        future: _api.getLogs(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }
          final logs = snapshot.data ?? [];
          if (logs.isEmpty) return const Center(child: Text("No logs found."));

          return ListView.builder(
            itemCount: logs.length,
            itemBuilder: (context, index) {
              final log = logs[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  leading: const Icon(Icons.security, color: Colors.indigo),
                  title: Text(log['reason'] ?? "Unknown Event"),
                  subtitle: Text("Device: ${log['deviceId']}\nTime: ${log['timestamp']}"),
                  isThreeLine: true,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
