import 'package:flutter/material.dart';
import '../models/post_model.dart';

class ModerationBadge extends StatelessWidget {
  final PostStatus status;

  const ModerationBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    if (status == PostStatus.approved) {
      return const SizedBox.shrink(); // Normal post, no clutter badge
    }

    Color bgColor;
    Color textColor;
    String label;
    IconData icon;

    switch (status) {
      case PostStatus.crisisPriority:
        bgColor = Colors.red.shade100;
        textColor = Colors.red.shade900;
        label = 'Crisis Priority';
        icon = Icons.priority_high;
        break;
      case PostStatus.blockedHarmful:
        bgColor = Colors.grey.shade300;
        textColor = Colors.grey.shade800;
        label = 'Blocked (Harmful)';
        icon = Icons.block;
        break;
      case PostStatus.pending:
        bgColor = Colors.amber.shade100;
        textColor = Colors.amber.shade900;
        label = 'Pending Review';
        icon = Icons.hourglass_top;
        break;
      case PostStatus.heldForReview:
        bgColor = Colors.orange.shade100;
        textColor = Colors.orange.shade900;
        label = 'Held for Review';
        icon = Icons.flag;
        break;
      case PostStatus.approved:
        bgColor = Colors.green.shade100;
        textColor = Colors.green.shade900;
        label = 'Approved';
        icon = Icons.check_circle_outline;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: textColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}
