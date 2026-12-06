enum PostStatus {
  pending,
  approved,
  crisisPriority,
  blockedHarmful,
  heldForReview,
}

class Post {
  final String id;
  final String roomId;
  final String authorUid;
  final String anonymousHandle;
  final int avatarIndex;
  final String title;
  final String content;
  final DateTime timestamp;
  final PostStatus status;
  final bool isAnswered;
  final int reportCount;
  final int replyCount;
  final String? moderationReason;

  Post({
    required this.id,
    required this.roomId,
    required this.authorUid,
    required this.anonymousHandle,
    this.avatarIndex = 0,
    required this.title,
    required this.content,
    DateTime? timestamp,
    this.status = PostStatus.pending,
    this.isAnswered = false,
    this.reportCount = 0,
    this.replyCount = 0,
    this.moderationReason,
  }) : timestamp = timestamp ?? DateTime.now();

  bool get isCrisisPriority => status == PostStatus.crisisPriority;
  bool get isVisible => status == PostStatus.approved || status == PostStatus.crisisPriority;
  bool get isAutoHidden => reportCount >= 3;

  Post copyWith({
    String? id,
    String? roomId,
    String? authorUid,
    String? anonymousHandle,
    int? avatarIndex,
    String? title,
    String? content,
    DateTime? timestamp,
    PostStatus? status,
    bool? isAnswered,
    int? reportCount,
    int? replyCount,
    String? moderationReason,
  }) {
    return Post(
      id: id ?? this.id,
      roomId: roomId ?? this.roomId,
      authorUid: authorUid ?? this.authorUid,
      anonymousHandle: anonymousHandle ?? this.anonymousHandle,
      avatarIndex: avatarIndex ?? this.avatarIndex,
      title: title ?? this.title,
      content: content ?? this.content,
      timestamp: timestamp ?? this.timestamp,
      status: status ?? this.status,
      isAnswered: isAnswered ?? this.isAnswered,
      reportCount: reportCount ?? this.reportCount,
      replyCount: replyCount ?? this.replyCount,
      moderationReason: moderationReason ?? this.moderationReason,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'roomId': roomId,
      'authorUid': authorUid,
      'anonymousHandle': anonymousHandle,
      'avatarIndex': avatarIndex,
      'title': title,
      'content': content,
      'timestamp': timestamp.toIso8601String(),
      'status': status.name,
      'isAnswered': isAnswered,
      'reportCount': reportCount,
      'replyCount': replyCount,
      'moderationReason': moderationReason,
    };
  }

  factory Post.fromMap(Map<String, dynamic> map) {
    return Post(
      id: map['id'] ?? '',
      roomId: map['roomId'] ?? 'general',
      authorUid: map['authorUid'] ?? '',
      anonymousHandle: map['anonymousHandle'] ?? 'AnonymousPeer',
      avatarIndex: map['avatarIndex'] ?? 0,
      title: map['title'] ?? '',
      content: map['content'] ?? '',
      timestamp: map['timestamp'] != null
          ? DateTime.parse(map['timestamp'])
          : DateTime.now(),
      status: PostStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => PostStatus.pending,
      ),
      isAnswered: map['isAnswered'] ?? false,
      reportCount: map['reportCount'] ?? 0,
      replyCount: map['replyCount'] ?? 0,
      moderationReason: map['moderationReason'],
    );
  }
}
