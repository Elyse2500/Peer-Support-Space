import 'package:flutter/material.dart';

class AnonymousAvatar extends StatelessWidget {
  final int avatarIndex;
  final String handle;
  final double radius;
  final bool isVerifiedListener;

  const AnonymousAvatar({
    super.key,
    required this.avatarIndex,
    required this.handle,
    this.radius = 20,
    this.isVerifiedListener = false,
  });

  static const List<Color> _avatarColors = [
    Color(0xFFE57373), // Red accent
    Color(0xFF81C784), // Green accent
    Color(0xFF64B5F6), // Blue accent
    Color(0xFFFFB74D), // Orange accent
    Color(0xFFBA68C8), // Purple accent
    Color(0xFF4DB6AC), // Teal accent
  ];

  static const List<IconData> _avatarIcons = [
    Icons.face_retouching_natural,
    Icons.pets,
    Icons.spa,
    Icons.eco,
    Icons.auto_awesome,
    Icons.wb_sunny,
  ];

  @override
  Widget build(BuildContext context) {
    final color = _avatarColors[avatarIndex % _avatarColors.length];
    final icon = _avatarIcons[avatarIndex % _avatarIcons.length];

    return Stack(
      clipBehavior: Clip.none,
      children: [
        CircleAvatar(
          radius: radius,
          backgroundColor: color.withValues(alpha: 0.2),
          child: Icon(
            icon,
            color: color,
            size: radius * 1.1,
          ),
        ),
        if (isVerifiedListener)
          Positioned(
            right: -2,
            bottom: -2,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: const BoxDecoration(
                color: Colors.blueAccent,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.verified,
                color: Colors.white,
                size: 14,
              ),
            ),
          ),
      ],
    );
  }
}
