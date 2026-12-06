import 'package:flutter/material.dart';
import '../repositories/peer_support_repository.dart';
import '../models/post_model.dart';
import '../models/reply_model.dart';
import '../models/user_model.dart';
import '../models/moderation_model.dart';
import '../services/ai_moderation_service.dart';
import '../widgets/anonymous_avatar.dart';
import 'crisis_help_screen.dart';

class PostDetailScreen extends StatefulWidget {
  final PeerSupportRepository repository;
  final String postId;

  const PostDetailScreen({
    super.key,
    required this.repository,
    required this.postId,
  });

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
  final TextEditingController _replyController = TextEditingController();
  AppUser? _currentUser;
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final user = await widget.repository.getCurrentUser();
    setState(() => _currentUser = user);
  }

  Future<void> _submitReply(Post post) async {
    final content = _replyController.text.trim();
    if (content.isEmpty) return;

    setState(() => _isSending = true);

    try {
      final modResult = await AiModerationService.moderateText('Reply', content);

      if (modResult.action == ModerationAction.crisisEscalate) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Crisis language detected in reply. Redirecting to emergency resources...'),
            backgroundColor: Colors.red,
          ),
        );

        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const CrisisHelpScreen()),
        );

        _replyController.clear();
        return;
      }

      if (modResult.action == ModerationAction.blockHarmful) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Reply Blocked: ${modResult.reason}'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      final newReply = Reply(
        id: 'reply_${DateTime.now().millisecondsSinceEpoch}',
        postId: post.id,
        authorUid: _currentUser?.uid ?? 'anon',
        anonymousHandle: _currentUser?.anonymousHandle ?? 'AnonymousPeer',
        avatarIndex: _currentUser?.avatarIndex ?? 0,
        isPeerListener: _currentUser?.isVerifiedListener ?? false,
        content: content,
        status: modResult.action == ModerationAction.holdForReview
            ? ReplyStatus.heldForReview
            : ReplyStatus.approved,
        moderationReason: modResult.reason,
      );

      await widget.repository.createReply(newReply);
      _replyController.clear();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Reply posted successfully.'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error replying: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  Future<void> _escalatePostAsCrisis(Post post) async {
    await widget.repository.updatePostStatus(
      post.id,
      PostStatus.crisisPriority,
      'Escalated to crisis priority by peer listener.',
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Post escalated to Priority Crisis for peer listeners.'),
        backgroundColor: Colors.orange,
      ),
    );
  }

  Future<void> _reportPost(Post post) async {
    if (_currentUser == null) return;
    await widget.repository.reportPost(post.id, _currentUser!.uid, 'Inappropriate or harmful');

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Report submitted. Thank you for keeping the space safe.')),
    );
  }

  Future<void> _blockAuthor(String authorUid, String handle) async {
    if (_currentUser == null) return;
    await widget.repository.blockUser(_currentUser!.uid, authorUid);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Blocked $handle. Their content is hidden.')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final dummyPost = Post(
      id: widget.postId,
      roomId: 'general',
      authorUid: 'author_123',
      anonymousHandle: 'AnonymousPeer',
      title: 'Seeking support & someone to listen',
      content: 'Sharing my struggle here anonymously. Thank you for listening.',
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Struggle Detail'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (val) {
              if (val == 'report') {
                _reportPost(dummyPost);
              } else if (val == 'block') {
                _blockAuthor(dummyPost.authorUid, dummyPost.anonymousHandle);
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'report',
                child: Row(
                  children: [
                    Icon(Icons.flag, color: Colors.orange, size: 18),
                    SizedBox(width: 8),
                    Text('Report Post'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'block',
                child: Row(
                  children: [
                    Icon(Icons.block, color: Colors.red, size: 18),
                    SizedBox(width: 8),
                    Text('Block User'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: StreamBuilder<List<Reply>>(
        stream: widget.repository.streamPostReplies(widget.postId),
        builder: (context, replySnapshot) {
          final replies = replySnapshot.data ?? [];

          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _buildPostHeader(dummyPost),
                    const Divider(height: 32),
                    Text(
                      'Replies (${replies.length})',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (replies.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 24.0),
                        child: Center(
                          child: Text(
                            'No replies yet. Share some warmth or encouragement.',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ),
                      )
                    else
                      ...replies.map((r) => _buildReplyTile(r)),
                  ],
                ),
              ),
              _buildReplyInput(dummyPost),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPostHeader(Post post) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AnonymousAvatar(avatarIndex: post.avatarIndex, handle: post.anonymousHandle, radius: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(post.anonymousHandle, style: const TextStyle(fontWeight: FontWeight.bold)),
                    const Text('Seeking support', style: TextStyle(fontSize: 11, color: Colors.grey)),
                  ],
                ),
              ),
              if (_currentUser != null && _currentUser!.isVerifiedListener)
                TextButton.icon(
                  style: TextButton.styleFrom(foregroundColor: Colors.red),
                  icon: const Icon(Icons.priority_high, size: 16),
                  label: const Text('Escalate Crisis', style: TextStyle(fontSize: 11)),
                  onPressed: () => _escalatePostAsCrisis(post),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            post.title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            post.content,
            style: const TextStyle(fontSize: 14, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _buildReplyTile(Reply reply) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: reply.isPeerListener ? Colors.teal.shade50 : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: reply.isPeerListener ? Colors.teal.shade200 : Colors.grey.shade300,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AnonymousAvatar(
                avatarIndex: reply.avatarIndex,
                handle: reply.anonymousHandle,
                radius: 14,
                isVerifiedListener: reply.isPeerListener,
              ),
              const SizedBox(width: 8),
              Text(
                reply.anonymousHandle,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              if (reply.isPeerListener) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.teal.shade700,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Verified Listener',
                    style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.flag_outlined, size: 16, color: Colors.grey),
                onPressed: () => widget.repository.reportReply(reply.id, _currentUser?.uid ?? '', 'Inappropriate'),
                tooltip: 'Report Reply',
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(reply.content, style: const TextStyle(fontSize: 13, height: 1.3)),
        ],
      ),
    );
  }

  Widget _buildReplyInput(Post post) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _replyController,
              decoration: InputDecoration(
                hintText: _currentUser != null && _currentUser!.isVerifiedListener
                    ? 'Reply as Verified Listener...'
                    : 'Share supportive words...',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(24)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            style: IconButton.styleFrom(
              backgroundColor: Theme.of(context).primaryColor,
              foregroundColor: Colors.white,
            ),
            icon: _isSending
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                  )
                : const Icon(Icons.send),
            onPressed: _isSending ? null : () => _submitReply(post),
          ),
        ],
      ),
    );
  }
}
