enum ReplyStatus {
  pending,
  approved,
  crisisPriority,
  blockedHarmful,
  heldForReview,
}

class Reply {
  final String id;
  final String postId;
  final String authorUid;
  final String anonymousHandle;
  final int avatarIndex;
  final bool isPeerListener;
  final String content;
  final DateTime timestamp;
  final ReplyStatus status;
  final String? moderationReason;

  Reply({
    required this.id,
    required this.postId,
    required this.authorUid,
    required this.anonymousHandle,
    this.avatarIndex = 0,
    required this.isPeerListener,
    required this.content,
    DateTime? timestamp,
    this.status = ReplyStatus.pending,
    this.moderationReason,
  }) : timestamp = timestamp ?? DateTime.now();

  bool get isVisible => status == ReplyStatus.approved || status == ReplyStatus.crisisPriority;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'postId': postId,
      'authorUid': authorUid,
      'anonymousHandle': anonymousHandle,
      'avatarIndex': avatarIndex,
      'isPeerListener': isPeerListener,
      'content': content,
      'timestamp': timestamp.toIso8601String(),
      'status': status.name,
      'moderationReason': moderationReason,
    };
  }

  factory Reply.fromMap(Map<String, dynamic> map) {
    return Reply(
      id: map['id'] ?? '',
      postId: map['postId'] ?? '',
      authorUid: map['authorUid'] ?? '',
      anonymousHandle: map['anonymousHandle'] ?? 'AnonymousPeer',
      avatarIndex: map['avatarIndex'] ?? 0,
      isPeerListener: map['isPeerListener'] ?? false,
      content: map['content'] ?? '',
      timestamp: map['timestamp'] != null
          ? DateTime.parse(map['timestamp'])
          : DateTime.now(),
      status: ReplyStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => ReplyStatus.pending,
      ),
      moderationReason: map['moderationReason'],
    );
  }
}
