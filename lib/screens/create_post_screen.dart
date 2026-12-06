import 'package:flutter/material.dart';
import '../repositories/peer_support_repository.dart';
import '../models/user_model.dart';
import '../models/room_model.dart';
import '../models/post_model.dart';
import '../models/moderation_model.dart';
import '../services/ai_moderation_service.dart';
import '../widgets/anonymous_avatar.dart';
import 'crisis_help_screen.dart';

class CreatePostScreen extends StatefulWidget {
  final PeerSupportRepository repository;
  final List<TopicRoom> rooms;

  const CreatePostScreen({
    super.key,
    required this.repository,
    required this.rooms,
  });

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  String _selectedRoomId = 'general';
  AppUser? _user;
  bool _isLoading = false;
  String? _moderationFeedback;

  @override
  void initState() {
    super.initState();
    if (widget.rooms.isNotEmpty) {
      _selectedRoomId = widget.rooms.first.id;
    }
    _loadUser();
  }

  Future<void> _loadUser() async {
    final user = await widget.repository.getCurrentUser();
    setState(() => _user = user);
  }

  String? _validateTitle(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Post title is required.';
    }
    if (value.trim().length < 5) {
      return 'Title must be at least 5 characters long.';
    }
    return null;
  }

  String? _validateContent(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Content is required. Please describe what you are going through.';
    }
    if (value.trim().length < 10) {
      return 'Content must be at least 10 characters long.';
    }
    return null;
  }

  Future<void> _submitPost() async {
    if (!_formKey.currentState!.validate()) return;

    final title = _titleController.text.trim();
    final content = _contentController.text.trim();

    if (_user != null && _user!.isRateLimited) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Rate limit reached: Maximum 3 posts per hour. Please take a rest.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _moderationFeedback = 'Evaluating content safety with AI Moderation...';
    });

    try {
      // Run AI Moderation Pipeline
      final modResult = await AiModerationService.moderateText(title, content);

      if (modResult.action == ModerationAction.crisisEscalate) {
        final log = ModerationLog(
          id: 'mod_${DateTime.now().millisecondsSinceEpoch}',
          targetId: 'pending_post',
          targetType: 'post',
          authorUid: _user?.uid ?? 'anon',
          contentSnippet: content,
          action: ModerationAction.crisisEscalate,
          reason: modResult.reason,
          detectedKeywords: modResult.detectedKeywords,
        );
        await widget.repository.logModerationDecision(log);

        final crisisPost = Post(
          id: 'post_${DateTime.now().millisecondsSinceEpoch}',
          roomId: _selectedRoomId,
          authorUid: _user?.uid ?? 'anon',
          anonymousHandle: _user?.anonymousHandle ?? 'AnonymousPeer',
          avatarIndex: _user?.avatarIndex ?? 0,
          title: title,
          content: content,
          status: PostStatus.crisisPriority,
          moderationReason: 'Escalated to crisis priority by AI moderation.',
        );
        await widget.repository.createPost(crisisPost);

        if (!mounted) return;
        setState(() => _isLoading = false);

        await Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const CrisisHelpScreen()),
        );

        if (!mounted) return;
        Navigator.pop(context, true);
        return;
      }

      if (modResult.action == ModerationAction.blockHarmful) {
        setState(() {
          _isLoading = false;
          _moderationFeedback =
              'Content Blocked: ${modResult.reason}\nOur community prohibits bullying, harassment, or abusive language.';
        });

        await widget.repository.logModerationDecision(ModerationLog(
          id: 'mod_${DateTime.now().millisecondsSinceEpoch}',
          targetId: 'blocked_post',
          targetType: 'post',
          authorUid: _user?.uid ?? 'anon',
          contentSnippet: content,
          action: ModerationAction.blockHarmful,
          reason: modResult.reason,
          detectedKeywords: modResult.detectedKeywords,
        ));

        return;
      }

      final newPost = Post(
        id: 'post_${DateTime.now().millisecondsSinceEpoch}',
        roomId: _selectedRoomId,
        authorUid: _user?.uid ?? 'anon',
        anonymousHandle: _user?.anonymousHandle ?? 'AnonymousPeer',
        avatarIndex: _user?.avatarIndex ?? 0,
        title: title,
        content: content,
        status: modResult.action == ModerationAction.holdForReview
            ? PostStatus.heldForReview
            : PostStatus.approved,
        moderationReason: modResult.reason,
      );

      await widget.repository.createPost(newPost);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(modResult.action == ModerationAction.holdForReview
              ? 'Post submitted and held for moderation review.'
              : 'Struggle posted safely.'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error posting struggle: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Post a Struggle'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_user != null)
                Row(
                  children: [
                    AnonymousAvatar(
                      avatarIndex: _user!.avatarIndex,
                      handle: _user!.anonymousHandle,
                      radius: 20,
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Posting as ${_user!.anonymousHandle}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const Text(
                          '100% Anonymous to peers',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                  ],
                ),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                initialValue: _selectedRoomId,
                decoration: const InputDecoration(
                  labelText: 'Topic Room',
                  border: OutlineInputBorder(),
                ),
                items: widget.rooms.map((room) {
                  return DropdownMenuItem(
                    value: room.id,
                    child: Text(room.name),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedRoomId = val);
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _titleController,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                decoration: const InputDecoration(
                  labelText: 'Title / Main Struggle Summary',
                  hintText: 'e.g. Feeling overwhelmed with exams',
                  border: OutlineInputBorder(),
                ),
                validator: _validateTitle,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _contentController,
                maxLines: 6,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                decoration: const InputDecoration(
                  labelText: 'Describe what you are going through',
                  hintText: 'Share as much or as little as you feel comfortable with...',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
                validator: _validateContent,
              ),
              if (_moderationFeedback != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red.shade300),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.warning, color: Colors.red.shade700),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _moderationFeedback!,
                          style: TextStyle(color: Colors.red.shade900, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: _isLoading ? null : _submitPost,
                  icon: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : const Icon(Icons.send),
                  label: Text(
                    _isLoading ? 'Checking Moderation...' : 'Publish Post Safely',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
