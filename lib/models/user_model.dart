import 'dart:math';

enum UserRole {
  standard,
  verifiedListener,
  admin,
}

class AppUser {
  final String uid;
  final String anonymousHandle;
  final int avatarIndex;
  final UserRole role;
  final Set<String> blockedUids;
  final int postCount;
  final DateTime? lastPostTimestamp;
  final DateTime createdAt;

  AppUser({
    required this.uid,
    required this.anonymousHandle,
    this.avatarIndex = 0,
    this.role = UserRole.standard,
    Set<String>? blockedUids,
    this.postCount = 0,
    this.lastPostTimestamp,
    DateTime? createdAt,
  })  : blockedUids = blockedUids ?? {},
        createdAt = createdAt ?? DateTime.now();

  bool get isVerifiedListener => role == UserRole.verifiedListener || role == UserRole.admin;
  bool get isAdmin => role == UserRole.admin;

  bool get isRateLimited {
    if (lastPostTimestamp == null) return false;
    // Rate limit: max 3 posts per hour
    final difference = DateTime.now().difference(lastPostTimestamp!);
    return difference.inMinutes < 60 && postCount >= 3;
  }

  AppUser copyWith({
    String? uid,
    String? anonymousHandle,
    int? avatarIndex,
    UserRole? role,
    Set<String>? blockedUids,
    int? postCount,
    DateTime? lastPostTimestamp,
    DateTime? createdAt,
  }) {
    return AppUser(
      uid: uid ?? this.uid,
      anonymousHandle: anonymousHandle ?? this.anonymousHandle,
      avatarIndex: avatarIndex ?? this.avatarIndex,
      role: role ?? this.role,
      blockedUids: blockedUids ?? this.blockedUids,
      postCount: postCount ?? this.postCount,
      lastPostTimestamp: lastPostTimestamp ?? this.lastPostTimestamp,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'anonymousHandle': anonymousHandle,
      'avatarIndex': avatarIndex,
      'role': role.name,
      'blockedUids': blockedUids.toList(),
      'postCount': postCount,
      'lastPostTimestamp': lastPostTimestamp?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory AppUser.fromMap(Map<String, dynamic> map) {
    return AppUser(
      uid: map['uid'] ?? '',
      anonymousHandle: map['anonymousHandle'] ?? 'AnonymousPeer',
      avatarIndex: map['avatarIndex'] ?? 0,
      role: UserRole.values.firstWhere(
        (e) => e.name == map['role'],
        orElse: () => UserRole.standard,
      ),
      blockedUids: Set<String>.from(map['blockedUids'] ?? []),
      postCount: map['postCount'] ?? 0,
      lastPostTimestamp: map['lastPostTimestamp'] != null
          ? DateTime.parse(map['lastPostTimestamp'])
          : null,
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
    );
  }

  static String generateAnonymousHandle() {
    final adjectives = [
      'Kind', 'Calm', 'Brave', 'Gentle', 'Quiet', 'Hopeful',
      'Patient', 'Warm', 'Resilient', 'Bright', 'Silent', 'Peaceful'
    ];
    final nouns = [
      'Panda', 'River', 'Willow', 'Oak', 'Sparrow', 'Star',
      'Harbor', 'Mountain', 'Cloud', 'Meadow', 'Forest', 'Ocean'
    ];
    final random = Random();
    final adj = adjectives[random.nextInt(adjectives.length)];
    final noun = nouns[random.nextInt(nouns.length)];
    final number = random.nextInt(90) + 10;
    return '$adj$noun$number';
  }
}
