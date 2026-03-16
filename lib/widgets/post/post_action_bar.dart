// lib/widgets/post/post_action_bar.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/post_model.dart';
import '../../utils/app_colors.dart';
import 'like_button.dart';
import 'save_button.dart';

/// Row below the image — black icons on white background:
///   ♡  💬  ⬆   ···   🔖
class PostActionBar extends StatelessWidget {
  final PostModel post;
  final VoidCallback onLike;
  final VoidCallback onSave;
  final VoidCallback onUnimplementedAction;

  const PostActionBar({
    super.key,
    required this.post,
    required this.onLike,
    required this.onSave,
    required this.onUnimplementedAction,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
      child: Row(
        children: [
          LikeButton(
            isLiked: post.isLiked,
            onTap: () { HapticFeedback.lightImpact(); onLike(); },
          ),
          const SizedBox(width: 16),
          _Tap(icon: Icons.chat_bubble_outline,  onTap: onUnimplementedAction),
          const SizedBox(width: 16),
          _Tap(icon: Icons.near_me_outlined,     onTap: onUnimplementedAction),
          const Spacer(),
          SaveButton(
            isSaved: post.isSaved,
            onTap: () { HapticFeedback.lightImpact(); onSave(); },
          ),
        ],
      ),
    );
  }
}

class _Tap extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _Tap({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Icon(icon, size: 24, color: AppColors.textPrimary),
  );
}