import 'dart:async';
import '../models/user_model.dart';
import '../models/room_model.dart';
import '../models/post_model.dart';
import '../models/reply_model.dart';
import '../models/moderation_model.dart';
import 'peer_support_repository.dart';

/// Comprehensive implementation of PeerSupportRepository with reactive streams,
/// full in-memory / local fallback, and Firebase integration structure.
class FirebaseRepository implements PeerSupportRepository {
  AppUser? _currentUser;

  // In-memory collections serving as the reactive local cloud data source
  final List<TopicRoom> _rooms = List.from(TopicRoom.defaultRooms);
  final List<Post> _posts = [];
  final List<Reply> _replies = [];
  final List<ModerationLog> _moderationLogs = [];
  final Set<String> _reports = {}; // "postId_reporterUid" or "replyId_reporterUid"

  // Stream Controllers for Realtime Updates with onListen replay
  late final StreamController<List<Post>> _postsStreamController =
      StreamController<List<Post>>.broadcast(onListen: () {
    _postsStreamController.add(List.from(_posts));
  });

  late final StreamController<List<Reply>> _repliesStreamController =
      StreamController<List<Reply>>.broadcast(onListen: () {
    _repliesStreamController.add(List.from(_replies));
  });

  late final StreamController<List<ModerationLog>> _moderationLogsStreamController =
      StreamController<List<ModerationLog>>.broadcast(onListen: () {
    _moderationLogsStreamController.add(List.from(_moderationLogs));
  });

  FirebaseRepository() {
    _seedInitialData();
  }

  void _seedInitialData() {
    // Seed initial posts for testing
    final p1 = Post(
      id: 'post_seed_1',
      roomId: 'stress',
      authorUid: 'user_seed_99',
      anonymousHandle: 'CalmPanda22',
      avatarIndex: 1,
      title: 'Feeling completely overwhelmed with finals week',
      content: 'I have 4 exams coming up and I haven\'t slept properly in days. Just looking for some encouragement or study tips.',
      timestamp: DateTime.now().subtract(const Duration(hours: 3)),
      status: PostStatus.approved,
      isAnswered: false,
    );

    final p2 = Post(
      id: 'post_seed_2',
      roomId: 'family',
      authorUid: 'user_seed_98',
      anonymousHandle: 'GentleWillow45',
      avatarIndex: 3,
      title: 'Family tension making home feel exhausting',
      content: 'Lately my parents keep arguing about money and high expectations. I don\'t know how to keep peace at home.',
      timestamp: DateTime.now().subtract(const Duration(hours: 1)),
      status: PostStatus.approved,
      isAnswered: false,
    );

    _posts.addAll([p1, p2]);
  }

  @override
  Future<AppUser> signInAnonymously() async {
    if (_currentUser != null) return _currentUser!;
    final handle = AppUser.generateAnonymousHandle();
    _currentUser = AppUser(
      uid: 'anon_uid_${DateTime.now().millisecondsSinceEpoch}',
      anonymousHandle: handle,
      avatarIndex: (DateTime.now().millisecondsSinceEpoch % 6),
      role: UserRole.standard,
    );
    return _currentUser!;
  }

  @override
  Future<AppUser?> getCurrentUser() async {
    return _currentUser;
  }

  @override
  Future<void> updateUserProfile(AppUser user) async {
    _currentUser = user;
  }

  @override
  Future<void> blockUser(String currentUid, String targetUid) async {
    if (_currentUser != null && _currentUser!.uid == currentUid) {
      final updatedBlocked = Set<String>.from(_currentUser!.blockedUids)..add(targetUid);
      _currentUser = _currentUser!.copyWith(blockedUids: updatedBlocked);
    }
    _notifyPostsChanged();
    _notifyRepliesChanged();
  }

  @override
  Future<void> unblockUser(String currentUid, String targetUid) async {
    if (_currentUser != null && _currentUser!.uid == currentUid) {
      final updatedBlocked = Set<String>.from(_currentUser!.blockedUids)..remove(targetUid);
      _currentUser = _currentUser!.copyWith(blockedUids: updatedBlocked);
    }
    _notifyPostsChanged();
    _notifyRepliesChanged();
  }

  @override
  Future<List<TopicRoom>> getRooms() async {
    // Return copy of default rooms with updated post counts
    return _rooms.map((room) {
      final count = _posts
          .where((p) => p.roomId == room.id && p.isVisible && !p.isAutoHidden)
          .length;
      return TopicRoom(
        id: room.id,
        name: room.name,
        description: room.description,
        iconName: room.iconName,
        colorValue: room.colorValue,
        postCount: count,
      );
    }).toList();
  }

  @override
  Stream<List<Post>> streamRoomPosts(String roomId) {
    return _postsStreamController.stream.map((posts) {
      return posts.where((p) {
        final isCorrectRoom = p.roomId == roomId;
        final isVisible = p.isVisible;
        final isNotBlocked = _currentUser == null || !_currentUser!.blockedUids.contains(p.authorUid);
        final isNotAutoHidden = !p.isAutoHidden;
        return isCorrectRoom && isVisible && isNotBlocked && isNotAutoHidden;
      }).toList()
        ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    });
  }

  @override
  Stream<List<Post>> streamUnansweredQueue() {
    return _postsStreamController.stream.map((posts) {
      final queue = posts.where((p) {
        final isUnanswered = !p.isAnswered;
        final isVisible = p.isVisible;
        final isNotBlocked = _currentUser == null || !_currentUser!.blockedUids.contains(p.authorUid);
        final isNotAutoHidden = !p.isAutoHidden;
        return isUnanswered && isVisible && isNotBlocked && isNotAutoHidden;
      }).toList();

      // Sort: Crisis Priority FIRST, then by newest
      queue.sort((a, b) {
        if (a.isCrisisPriority && !b.isCrisisPriority) return -1;
        if (!a.isCrisisPriority && b.isCrisisPriority) return 1;
        return b.timestamp.compareTo(a.timestamp);
      });
      return queue;
    });
  }

  @override
  Stream<List<Post>> streamAnsweredPosts(String listenerUid) {
    return _postsStreamController.stream.map((posts) {
      return posts.where((p) => p.isAnswered && p.isVisible).toList()
        ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    });
  }

  @override
  Future<Post> createPost(Post post) async {
    _posts.add(post);

    // Update user post metrics
    if (_currentUser != null && _currentUser!.uid == post.authorUid) {
      _currentUser = _currentUser!.copyWith(
        postCount: _currentUser!.postCount + 1,
        lastPostTimestamp: DateTime.now(),
      );
    }

    _notifyPostsChanged();
    return post;
  }

  @override
  Future<void> markPostAnswered(String postId, bool isAnswered) async {
    final index = _posts.indexWhere((p) => p.id == postId);
    if (index != -1) {
      _posts[index] = _posts[index].copyWith(isAnswered: isAnswered);
      _notifyPostsChanged();
    }
  }

  @override
  Future<void> reportPost(String postId, String reporterUid, String reason) async {
    final reportKey = '${postId}_$reporterUid';
    if (_reports.contains(reportKey)) return;
    _reports.add(reportKey);

    final index = _posts.indexWhere((p) => p.id == postId);
    if (index != -1) {
      final currentReports = _posts[index].reportCount;
      _posts[index] = _posts[index].copyWith(reportCount: currentReports + 1);

      // Log to moderation audit log
      await logModerationDecision(ModerationLog(
        id: 'report_log_${DateTime.now().millisecondsSinceEpoch}',
        targetId: postId,
        targetType: 'post',
        authorUid: _posts[index].authorUid,
        contentSnippet: _posts[index].content,
        action: ModerationAction.holdForReview,
        reason: 'Reported by user: $reason (Total reports: ${currentReports + 1})',
        detectedKeywords: ['user_report'],
      ));

      _notifyPostsChanged();
    }
  }

  @override
  Future<void> deletePost(String postId) async {
    _posts.removeWhere((p) => p.id == postId);
    _replies.removeWhere((r) => r.postId == postId);
    _notifyPostsChanged();
    _notifyRepliesChanged();
  }

  @override
  Future<void> updatePostStatus(String postId, PostStatus newStatus, String? reason) async {
    final index = _posts.indexWhere((p) => p.id == postId);
    if (index != -1) {
      _posts[index] = _posts[index].copyWith(
        status: newStatus,
        moderationReason: reason,
      );
      _notifyPostsChanged();
    }
  }

  @override
  Stream<List<Reply>> streamPostReplies(String postId) {
    return _repliesStreamController.stream.map((replies) {
      return replies.where((r) {
        final isSamePost = r.postId == postId;
        final isVisible = r.isVisible;
        final isNotBlocked = _currentUser == null || !_currentUser!.blockedUids.contains(r.authorUid);
        return isSamePost && isVisible && isNotBlocked;
      }).toList()
        ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
    });
  }

  @override
  Future<Reply> createReply(Reply reply) async {
    _replies.add(reply);

    // Update post reply count & marked answered if listener replied
    final postIndex = _posts.indexWhere((p) => p.id == reply.postId);
    if (postIndex != -1) {
      final currentReplyCount = _posts[postIndex].replyCount;
      final markAnswered = reply.isPeerListener || _posts[postIndex].isAnswered;
      _posts[postIndex] = _posts[postIndex].copyWith(
        replyCount: currentReplyCount + 1,
        isAnswered: markAnswered,
      );
      _notifyPostsChanged();
    }

    _notifyRepliesChanged();
    return reply;
  }

  @override
  Future<void> reportReply(String replyId, String reporterUid, String reason) async {
    final reportKey = '${replyId}_$reporterUid';
    if (_reports.contains(reportKey)) return;
    _reports.add(reportKey);

    final reply = _replies.firstWhere((r) => r.id == replyId, orElse: () => Reply(
      id: '', postId: '', authorUid: '', anonymousHandle: '', isPeerListener: false, content: ''
    ));

    if (reply.id.isNotEmpty) {
      await logModerationDecision(ModerationLog(
        id: 'report_reply_log_${DateTime.now().millisecondsSinceEpoch}',
        targetId: replyId,
        targetType: 'reply',
        authorUid: reply.authorUid,
        contentSnippet: reply.content,
        action: ModerationAction.holdForReview,
        reason: 'Reply reported by user: $reason',
        detectedKeywords: ['user_report'],
      ));
    }
  }

  @override
  Stream<List<ModerationLog>> streamModerationLogs() {
    return _moderationLogsStreamController.stream.map((logs) {
      return List<ModerationLog>.from(logs)..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    });
  }

  @override
  Future<void> logModerationDecision(ModerationLog log) async {
    _moderationLogs.add(log);
    _notifyLogsChanged();
  }

  void _notifyPostsChanged() {
    if (!_postsStreamController.isClosed) {
      _postsStreamController.add(List.from(_posts));
    }
  }

  void _notifyRepliesChanged() {
    if (!_repliesStreamController.isClosed) {
      _repliesStreamController.add(List.from(_replies));
    }
  }

  void _notifyLogsChanged() {
    if (!_moderationLogsStreamController.isClosed) {
      _moderationLogsStreamController.add(List.from(_moderationLogs));
    }
  }

  /// Initial trigger to publish current lists to newly subscribed streams
  void initStreams() {
    _notifyPostsChanged();
    _notifyRepliesChanged();
    _notifyLogsChanged();
  }
}
