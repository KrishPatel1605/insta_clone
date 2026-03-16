// lib/widgets/feed/end_of_feed_widget.dart

import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';

/// "You're all caught up" banner shown at the bottom of the feed.
class EndOfFeedWidget extends StatelessWidget {
  const EndOfFeedWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.divider, width: 1.5),
            ),
            child: const Icon(Icons.check, size: 32, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 12),
          const Text(
            "You're all caught up",
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 16,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            "You've seen all new posts from the past 3 days.",
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
