class TopicRoom {
  final String id;
  final String name;
  final String description;
  final String iconName;
  final int colorValue;
  final int postCount;

  const TopicRoom({
    required this.id,
    required this.name,
    required this.description,
    required this.iconName,
    required this.colorValue,
    this.postCount = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'iconName': iconName,
      'colorValue': colorValue,
      'postCount': postCount,
    };
  }

  factory TopicRoom.fromMap(Map<String, dynamic> map) {
    return TopicRoom(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      iconName: map['iconName'] ?? 'help_outline',
      colorValue: map['colorValue'] ?? 0xFF4A90E2,
      postCount: map['postCount'] ?? 0,
    );
  }

  static List<TopicRoom> get defaultRooms => const [
        TopicRoom(
          id: 'stress',
          name: 'Stress & Anxiety',
          description: 'Share your overwhelming feelings, pressure, or burnout.',
          iconName: 'psychology',
          colorValue: 0xFFE57373, // Soft Red
        ),
        TopicRoom(
          id: 'family',
          name: 'Family & Relationships',
          description: 'Talk through conflicts, expectations, or feeling misunderstood.',
          iconName: 'family_restroom',
          colorValue: 0xFF81C784, // Soft Green
        ),
        TopicRoom(
          id: 'school',
          name: 'School & Career',
          description: 'Exams, grades, future uncertainty, and academic pressure.',
          iconName: 'school',
          colorValue: 0xFF64B5F6, // Soft Blue
        ),
        TopicRoom(
          id: 'money',
          name: 'Money & Finances',
          description: 'Financial struggles, jobs, independence, and budgeting stress.',
          iconName: 'account_balance_wallet',
          colorValue: 0xFFFFB74D, // Soft Orange
        ),
        TopicRoom(
          id: 'general',
          name: 'General Support',
          description: 'Anything on your mind where you just need someone to listen.',
          iconName: 'favorite',
          colorValue: 0xFFA1887F, // Soft Warm Grey
        ),
      ];
}
