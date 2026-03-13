// lib/widgets/post_card.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../../models/post_model.dart';
import '../../utils/constants.dart';
import 'pinch_zoom_image.dart';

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
  late final PageController _pageController;
  int _currentImageIndex = 0;

  // Like animation
  late final AnimationController _likeAnimCtrl;
  late final Animation<double> _likeScale;
  bool _showLikeHeart = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _likeAnimCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _likeScale = TweenSequence([
      TweenSequenceItem(
          tween: Tween(begin: 0.0, end: 1.3)
              .chain(CurveTween(curve: Curves.easeOut)),
          weight: 50),
      TweenSequenceItem(
          tween: Tween(begin: 1.3, end: 1.0)
              .chain(CurveTween(curve: Curves.easeIn)),
          weight: 50),
    ]).animate(_likeAnimCtrl);
  }

  @override
  void dispose() {
    _pageController.dispose();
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
        _buildHeader(post),
        _buildImageArea(post),
        _buildActionBar(post),
        _buildLikesRow(post),
        _buildCaption(post),
        _buildTimestamp(post),
        const SizedBox(height: 4),
      ],
    );
  }

  // ── Header ────────────────────────────────────────────────────────────────

  Widget _buildHeader(PostModel post) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: post.user.hasStory && !post.user.hasSeenStory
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
              border: post.user.hasStory && !post.user.hasSeenStory
                  ? null
                  : Border.all(color: AppColors.divider),
            ),
            padding:
                post.user.hasStory && !post.user.hasSeenStory ? const EdgeInsets.all(1.5) : null,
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
                  placeholder: (_, __) =>
                      Container(color: AppColors.shimmerBase),
                  errorWidget: (_, __, ___) => const Icon(Icons.person, size: 20),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          // Username + location
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(post.user.username, style: AppTextStyles.usernameBold),
                    if (post.user.isVerified) ...[
                      const SizedBox(width: 4),
                      const Icon(Icons.verified,
                          size: 13, color: Color(0xFF0095F6)),
                    ],
                  ],
                ),
                if (post.location != null)
                  Text(post.location!, style: AppTextStyles.location),
              ],
            ),
          ),
          // More options
          GestureDetector(
            onTap: widget.onUnimplementedAction,
            child: const Padding(
              padding: EdgeInsets.all(8),
              child: Icon(Icons.more_horiz, size: 20),
            ),
          ),
        ],
      ),
    );
  }

  // ── Image area (carousel or single) ──────────────────────────────────────

  Widget _buildImageArea(PostModel post) {
    final isCarousel = post.imageUrls.length > 1;

    return Stack(
      alignment: Alignment.center,
      children: [
        GestureDetector(
          onDoubleTap: _handleDoubleTap,
          child: isCarousel
              ? _buildCarousel(post)
              : PinchZoomImage(imageUrl: post.imageUrls.first),
        ),
        // Double-tap like heart
        if (_showLikeHeart)
          ScaleTransition(
            scale: _likeScale,
            child: const Icon(
              Icons.favorite,
              color: Colors.white,
              size: 80,
              shadows: [
                Shadow(color: Colors.black26, blurRadius: 8),
              ],
            ),
          ),
        // Carousel indicator (top-right)
        if (isCarousel)
          Positioned(
            top: 14,
            right: 14,
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${_currentImageIndex + 1}/${post.imageUrls.length}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildCarousel(PostModel post) {
    return Column(
      children: [
        AspectRatio(
          aspectRatio: 1,
          child: PageView.builder(
            controller: _pageController,
            physics: const BouncingScrollPhysics(),
            onPageChanged: (i) => setState(() => _currentImageIndex = i),
            itemCount: post.imageUrls.length,
            itemBuilder: (_, i) => CachedNetworkImage(
              imageUrl: post.imageUrls[i],
              fit: BoxFit.cover,
              placeholder: (_, __) =>
                  Container(color: AppColors.shimmerBase),
              errorWidget: (_, __, ___) => Container(
                color: AppColors.shimmerBase,
                child: const Icon(Icons.broken_image_outlined,
                    size: 40, color: Colors.grey),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        SmoothPageIndicator(
          controller: _pageController,
          count: post.imageUrls.length,
          effect: const WormEffect(
            dotHeight: 6,
            dotWidth: 6,
            activeDotColor: Color(0xFF0095F6),
            dotColor: AppColors.divider,
            spacing: 5,
          ),
        ),
      ],
    );
  }

  // ── Action bar ────────────────────────────────────────────────────────────

  Widget _buildActionBar(PostModel post) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: Row(
        children: [
          // Like
          _LikeButton(
            isLiked: post.isLiked,
            onTap: () {
              HapticFeedback.lightImpact();
              widget.onLike();
            },
          ),
          const SizedBox(width: 16),
          // Comment
          GestureDetector(
            onTap: widget.onUnimplementedAction,
            child: const Icon(Icons.chat_bubble_outline,
                size: 24, color: AppColors.textPrimary),
          ),
          const SizedBox(width: 16),
          // Share
          GestureDetector(
            onTap: widget.onUnimplementedAction,
            child: const Icon(Icons.near_me_outlined,
                size: 24, color: AppColors.textPrimary),
          ),
          const Spacer(),
          // Save
          _SaveButton(
            isSaved: post.isSaved,
            onTap: () {
              HapticFeedback.lightImpact();
              widget.onSave();
            },
          ),
        ],
      ),
    );
  }

  // ── Likes row ─────────────────────────────────────────────────────────────

  Widget _buildLikesRow(PostModel post) {
    final displayCount = post.likeCount >= 1000
        ? '${(post.likeCount / 1000).toStringAsFixed(1)}K'
        : '${post.likeCount}';
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Text('$displayCount likes', style: AppTextStyles.likesCount),
    );
  }

  // ── Caption ───────────────────────────────────────────────────────────────

  Widget _buildCaption(PostModel post) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: '${post.user.username} ',
              style: AppTextStyles.usernameBold,
            ),
            TextSpan(
              text: post.caption,
              style: AppTextStyles.caption,
            ),
          ],
        ),
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  // ── Timestamp ─────────────────────────────────────────────────────────────

  Widget _buildTimestamp(PostModel post) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
      child: Text(
        timeago.format(post.createdAt).toUpperCase(),
        style: AppTextStyles.secondary,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Like button with animated heart
// ---------------------------------------------------------------------------

class _LikeButton extends StatefulWidget {
  final bool isLiked;
  final VoidCallback onTap;

  const _LikeButton({required this.isLiked, required this.onTap});

  @override
  State<_LikeButton> createState() => _LikeButtonState();
}

class _LikeButtonState extends State<_LikeButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _scale = TweenSequence([
      TweenSequenceItem(
          tween: Tween(begin: 1.0, end: 1.4)
              .chain(CurveTween(curve: Curves.easeOut)),
          weight: 50),
      TweenSequenceItem(
          tween: Tween(begin: 1.4, end: 1.0)
              .chain(CurveTween(curve: Curves.easeIn)),
          weight: 50),
    ]).animate(_ctrl);
  }

  @override
  void didUpdateWidget(_LikeButton old) {
    super.didUpdateWidget(old);
    if (widget.isLiked && !old.isLiked) {
      _ctrl.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: ScaleTransition(
        scale: _scale,
        child: Icon(
          widget.isLiked ? Icons.favorite : Icons.favorite_border,
          size: 26,
          color: widget.isLiked ? AppColors.liked : AppColors.textPrimary,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Save button
// ---------------------------------------------------------------------------

class _SaveButton extends StatefulWidget {
  final bool isSaved;
  final VoidCallback onTap;

  const _SaveButton({required this.isSaved, required this.onTap});

  @override
  State<_SaveButton> createState() => _SaveButtonState();
}

class _SaveButtonState extends State<_SaveButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    _scale = TweenSequence([
      TweenSequenceItem(
          tween: Tween(begin: 1.0, end: 1.3)
              .chain(CurveTween(curve: Curves.easeOut)),
          weight: 50),
      TweenSequenceItem(
          tween: Tween(begin: 1.3, end: 1.0)
              .chain(CurveTween(curve: Curves.easeIn)),
          weight: 50),
    ]).animate(_ctrl);
  }

  @override
  void didUpdateWidget(_SaveButton old) {
    super.didUpdateWidget(old);
    if (widget.isSaved != old.isSaved) _ctrl.forward(from: 0);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: ScaleTransition(
        scale: _scale,
        child: Icon(
          widget.isSaved ? Icons.bookmark : Icons.bookmark_border,
          size: 26,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}
