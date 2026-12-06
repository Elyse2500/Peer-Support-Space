import 'package:flutter/material.dart';
import '../repositories/peer_support_repository.dart';
import '../models/moderation_model.dart';

class AdminModerationLogsScreen extends StatelessWidget {
  final PeerSupportRepository repository;

  const AdminModerationLogsScreen({super.key, required this.repository});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Moderation Audit Logs'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<List<ModerationLog>>(
        stream: repository.streamModerationLogs(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final logs = snapshot.data ?? [];

          if (logs.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.security, size: 64, color: Colors.deepPurple.shade300),
                    const SizedBox(height: 16),
                    const Text(
                      'No Moderation Logs Yet',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'All AI moderation decisions and user reports will appear here for audit.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: logs.length,
            itemBuilder: (context, index) {
              final log = logs[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  leading: Icon(
                    log.action == ModerationAction.crisisEscalate
                        ? Icons.priority_high
                        : log.action == ModerationAction.blockHarmful
                            ? Icons.block
                            : Icons.flag,
                    color: log.action == ModerationAction.crisisEscalate
                        ? Colors.red
                        : log.action == ModerationAction.blockHarmful
                            ? Colors.black87
                            : Colors.orange,
                  ),
                  title: Text(
                    '${log.action.name.toUpperCase()} (${log.targetType})',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text('Reason: ${log.reason}', style: const TextStyle(fontSize: 12)),
                      Text('Snippet: "${log.contentSnippet}"',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 11, color: Colors.grey)),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
