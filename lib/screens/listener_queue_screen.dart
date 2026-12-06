import 'package:flutter/material.dart';
import '../repositories/peer_support_repository.dart';
import '../models/post_model.dart';
import '../widgets/anonymous_avatar.dart';
import '../widgets/moderation_badge.dart';
import 'post_detail_screen.dart';

class ListenerQueueScreen extends StatelessWidget {
  final PeerSupportRepository repository;

  const ListenerQueueScreen({super.key, required this.repository});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Unanswered Posts Queue'),
        backgroundColor: Colors.teal.shade700,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<List<Post>>(
        stream: repository.streamUnansweredQueue(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final queue = snapshot.data ?? [];

          if (queue.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.check_circle_outline, size: 64, color: Colors.teal.shade400),
                    const SizedBox(height: 16),
                    const Text(
                      'Queue Clear!',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'All unanswered posts have received support from verified peer listeners.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            );
          }

          return Column(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                color: Colors.teal.shade50,
                child: const Row(
                  children: [
                    Icon(Icons.lightbulb_outline, color: Colors.teal),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Priority Crisis posts are pinned at the top. Respond with active listening and warmth.',
                        style: TextStyle(fontSize: 12, color: Colors.teal),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: queue.length,
                  itemBuilder: (context, index) {
                    final post = queue[index];
                    return _buildQueueCard(context, post);
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildQueueCard(BuildContext context, Post post) {
    final isCrisis = post.isCrisisPriority;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: isCrisis ? const BorderSide(color: Colors.red, width: 2) : BorderSide.none,
      ),
      elevation: isCrisis ? 4 : 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                AnonymousAvatar(
                  avatarIndex: post.avatarIndex,
                  handle: post.anonymousHandle,
                  radius: 18,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(post.anonymousHandle, style: const TextStyle(fontWeight: FontWeight.bold)),
                      Text(post.roomId.toUpperCase(), style: const TextStyle(fontSize: 10, color: Colors.grey)),
                    ],
                  ),
                ),
                ModerationBadge(status: post.status),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              post.title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              post.content,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13, height: 1.3),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal.shade700,
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.reply, size: 16),
                  label: const Text('Respond as Listener'),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PostDetailScreen(
                          repository: repository,
                          postId: post.id,
                        ),
                      ),
                    );
                  },
                ),
                const Spacer(),
                TextButton(
                  onPressed: () => repository.markPostAnswered(post.id, true),
                  child: const Text('Mark Answered', style: TextStyle(fontSize: 12)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
