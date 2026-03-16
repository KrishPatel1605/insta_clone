// lib/widgets/post/post_card.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../../models/post_model.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_text_styles.dart';
import '../../utils/format_helpers.dart';
import 'post_action_bar.dart';
import 'post_header.dart';
import 'post_image_area.dart';

/// Classic Instagram post card — all on white, nothing overlaid on the image:
///
///   [header row]        ← PostHeader (avatar · username · ···)
///   [square image]      ← PostImageArea (1:1, pinch-zoom, carousel)
///   [action bar]        ← PostActionBar (♡ 💬 ⬆  🔖)
///   52 likes
///   username  caption…
///   View all N comments
///   2 HOURS AGO
class PostCard extends StatefulWidget {
  final PostModel post;
  final VoidCallback onLike;
  final VoidCallback onSave;
  final VoidCallback onUnimplementedAction;

  const PostCard({
    super.key,
    required this.post,
    required this.onLike,
    required this.onSave,
    required this.onUnimplementedAction,
  });

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _likeAnimCtrl;
  late final Animation<double> _likeScale;
  bool _showLikeHeart = false;

  @override
  void initState() {
    super.initState();
    _likeAnimCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _likeScale = TweenSequence([
      TweenSequenceItem(
        tween: Tween(begin: 0.0, end: 1.3)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.3, end: 1.0)
            .chain(CurveTween(curve: Curves.easeIn)),
        weight: 50,
      ),
    ]).animate(_likeAnimCtrl);
  }

  @override
  void dispose() {
    _likeAnimCtrl.dispose();
    super.dispose();
  }

  void _handleDoubleTap() {
    if (!widget.post.isLiked) {
      widget.onLike();
      HapticFeedback.lightImpact();
    }
    setState(() => _showLikeHeart = true);
    _likeAnimCtrl.forward(from: 0).then((_) {
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) setState(() => _showLikeHeart = false);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final post = widget.post;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Header
        PostHeader(post: post, onMoreTap: widget.onUnimplementedAction),

        // 2. Image (with double-tap heart burst stacked above it)
        Stack(
          alignment: Alignment.center,
          children: [
            PostImageArea(
              post: post,
              onDoubleTap: _handleDoubleTap,
              onPinchStart: () {},
              onPinchEnd: () {},
            ),
            if (_showLikeHeart)
              ScaleTransition(
                scale: _likeScale,
                child: const Icon(
                  Icons.favorite,
                  color: Colors.white,
                  size: 80,
                  shadows: [Shadow(color: Colors.black26, blurRadius: 8)],
                ),
              ),
          ],
        ),

        // 3. Action bar
        PostActionBar(
          post: post,
          onLike: widget.onLike,
          onSave: widget.onSave,
          onUnimplementedAction: widget.onUnimplementedAction,
        ),

        // 4. Likes count
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
          child: Text(
            '${formatCount(post.likeCount)} likes',
            style: AppTextStyles.likesCount,
          ),
        ),

        // 5. Username + caption inline
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
          child: RichText(
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            text: TextSpan(children: [
              TextSpan(
                text: '${post.user.username} ',
                style: AppTextStyles.usernameBold,
              ),
              TextSpan(
                text: post.caption,
                style: AppTextStyles.caption,
              ),
            ]),
          ),
        ),

        // 6. "View all N comments" in grey
        if (post.commentCount > 0)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 3, 12, 0),
            child: Text(
              'View all ${post.commentCount} comments',
              style: AppTextStyles.secondary,
            ),
          ),

        // 7. Timestamp
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 3, 12, 8),
          child: Text(
            timeago.format(post.createdAt).toUpperCase(),
            style: AppTextStyles.secondary,
          ),
        ),
      ],
    );
  }
}