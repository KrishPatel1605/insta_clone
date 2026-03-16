// lib/widgets/post/post_image_area.dart

import 'package:flutter/material.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../../models/post_model.dart';
import '../../utils/app_colors.dart';
import '../common/pinch_zoom_image.dart';

/// Square (1:1) image area — single photo or carousel PageView.
/// No overlays. Header lives above this widget; actions below it.
class PostImageArea extends StatefulWidget {
  final PostModel post;
  final VoidCallback onDoubleTap;
  final VoidCallback onPinchStart;
  final VoidCallback onPinchEnd;

  const PostImageArea({
    super.key,
    required this.post,
    required this.onDoubleTap,
    required this.onPinchStart,
    required this.onPinchEnd,
  });

  @override
  State<PostImageArea> createState() => _PostImageAreaState();
}

class _PostImageAreaState extends State<PostImageArea> {
  late final PageController _pageController;
  int _currentIndex = 0;
  bool _isPinching = false;

  bool get _isCarousel => widget.post.imageUrls.length > 1;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Square image (or carousel)
        Stack(
          alignment: Alignment.center,
          children: [
            _isCarousel ? _buildCarousel() : _buildSingleImage(),
            // Slide counter badge  "1 / 3"
            if (_isCarousel)
              Positioned(
                top: 12, right: 12,
                child: _SlideBadge(
                  current: _currentIndex + 1,
                  total: widget.post.imageUrls.length,
                ),
              ),
          ],
        ),
        // Dot indicator — only for carousel, sits below image
        if (_isCarousel)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: SmoothPageIndicator(
              controller: _pageController,
              count: widget.post.imageUrls.length,
              effect: const WormEffect(
                dotHeight: 6,
                dotWidth: 6,
                activeDotColor: AppColors.igBlue,
                dotColor: AppColors.divider,
                spacing: 5,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSingleImage() {
    return PinchZoomImage(
      imageUrl: widget.post.imageUrls.first,
      aspectRatio: 1.0,
      onDoubleTap: widget.onDoubleTap,
    );
  }

  Widget _buildCarousel() {
    return AspectRatio(
      aspectRatio: 1.0,
      child: PageView.builder(
        controller: _pageController,
        physics: _isPinching
            ? const NeverScrollableScrollPhysics()
            : const BouncingScrollPhysics(),
        onPageChanged: (i) => setState(() => _currentIndex = i),
        itemCount: widget.post.imageUrls.length,
        itemBuilder: (_, i) => PinchZoomImage(
          imageUrl: widget.post.imageUrls[i],
          aspectRatio: 1.0,
          onDoubleTap: widget.onDoubleTap,
          onPinchStart: () {
            setState(() => _isPinching = true);
            widget.onPinchStart();
          },
          onPinchEnd: () {
            setState(() => _isPinching = false);
            widget.onPinchEnd();
          },
        ),
      ),
    );
  }
}

// ── "2 / 4" badge ─────────────────────────────────────────────────────────

class _SlideBadge extends StatelessWidget {
  final int current;
  final int total;
  const _SlideBadge({required this.current, required this.total});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        '$current / $total',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}