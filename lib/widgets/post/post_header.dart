// lib/widgets/post/post_header.dart

import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../models/post_model.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_text_styles.dart';

/// Row above the image:  [avatar]  username  ·  location?  ···
class PostHeader extends StatelessWidget {
  final PostModel post;
  final VoidCallback onMoreTap;

  const PostHeader({super.key, required this.post, required this.onMoreTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          _Avatar(post: post),
          const SizedBox(width: 10),
          Expanded(child: _UsernameBlock(post: post)),
          GestureDetector(
            onTap: onMoreTap,
            child: const Padding(
              padding: EdgeInsets.all(8),
              child: Icon(Icons.more_horiz, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Small circular avatar (32 px) with optional story gradient ring ────────

class _Avatar extends StatelessWidget {
  final PostModel post;
  const _Avatar({required this.post});

  bool get _hasUnseenStory => post.user.hasStory && !post.user.hasSeenStory;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      padding: _hasUnseenStory ? const EdgeInsets.all(1.5) : null,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: _hasUnseenStory
            ? const LinearGradient(
                colors: [
                  AppColors.storyGradientStart,
                  AppColors.storyGradientMid,
                  AppColors.storyGradientEnd,
                ],
                begin: Alignment.bottomLeft,
                end: Alignment.topRight,
              )
            : null,
        border: _hasUnseenStory ? null : Border.all(color: AppColors.divider),
      ),
      child: Container(
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
        ),
        padding: const EdgeInsets.all(1),
        child: ClipOval(
          child: CachedNetworkImage(
            imageUrl: post.user.avatarUrl,
            fit: BoxFit.cover,
            placeholder: (_, __) => Container(color: AppColors.shimmerBase),
            errorWidget: (_, __, ___) =>
                const Icon(Icons.person, size: 20),
          ),
        ),
      ),
    );
  }
}

// ── Username + verified badge + optional location ─────────────────────────

class _UsernameBlock extends StatelessWidget {
  final PostModel post;
  const _UsernameBlock({required this.post});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(children: [
          Text(post.user.username, style: AppTextStyles.usernameBold),
          if (post.user.isVerified) ...[
            const SizedBox(width: 4),
            const Icon(Icons.verified, size: 13, color: AppColors.igBlue),
          ],
        ]),
        if (post.location != null)
          Text(post.location!, style: AppTextStyles.location),
      ],
    );
  }
}