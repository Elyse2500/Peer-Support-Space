enum ModerationAction {
  approve,
  crisisEscalate,
  blockHarmful,
  holdForReview,
}

class ModerationResult {
  final ModerationAction action;
  final String reason;
  final double confidenceScore;
  final List<String> detectedKeywords;

  const ModerationResult({
    required this.action,
    required this.reason,
    this.confidenceScore = 1.0,
    this.detectedKeywords = const [],
  });
}

class ModerationLog {
  final String id;
  final String targetId; // Post or Reply ID
  final String targetType; // 'post' or 'reply'
  final String authorUid;
  final String contentSnippet;
  final ModerationAction action;
  final String reason;
  final List<String> detectedKeywords;
  final DateTime timestamp;

  ModerationLog({
    required this.id,
    required this.targetId,
    required this.targetType,
    required this.authorUid,
    required this.contentSnippet,
    required this.action,
    required this.reason,
    required this.detectedKeywords,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'targetId': targetId,
      'targetType': targetType,
      'authorUid': authorUid,
      'contentSnippet': contentSnippet,
      'action': action.name,
      'reason': reason,
      'detectedKeywords': detectedKeywords,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory ModerationLog.fromMap(Map<String, dynamic> map) {
    return ModerationLog(
      id: map['id'] ?? '',
      targetId: map['targetId'] ?? '',
      targetType: map['targetType'] ?? 'post',
      authorUid: map['authorUid'] ?? '',
      contentSnippet: map['contentSnippet'] ?? '',
      action: ModerationAction.values.firstWhere(
        (e) => e.name == map['action'],
        orElse: () => ModerationAction.approve,
      ),
      reason: map['reason'] ?? '',
      detectedKeywords: List<String>.from(map['detectedKeywords'] ?? []),
      timestamp: map['timestamp'] != null
          ? DateTime.parse(map['timestamp'])
          : DateTime.now(),
    );
  }
}
