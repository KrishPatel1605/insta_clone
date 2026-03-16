// lib/widgets/feed/shimmer_feed.dart

import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../utils/app_colors.dart';

/// Full-screen shimmer matching the classic post card layout (1:1 image).
class ShimmerFeed extends StatelessWidget {
  const ShimmerFeed({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.shimmerBase,
      highlightColor: AppColors.shimmerHighlight,
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _StoriesShimmer(),
            const Divider(height: 1, color: AppColors.divider),
            ...List.generate(2, (_) => const _PostShimmer()),
          ],
        ),
      ),
    );
  }
}

class _StoriesShimmer extends StatelessWidget {
  const _StoriesShimmer();
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        itemCount: 7,
        itemBuilder: (_, __) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Column(children: [
            Container(
              width: 58, height: 58,
              decoration: const BoxDecoration(
                color: Colors.white, shape: BoxShape.circle,
              ),
            ),
            const SizedBox(height: 5),
            Container(width: 50, height: 9, color: Colors.white),
          ]),
        ),
      ),
    );
  }
}

/// Skeleton for one classic post card:
///   header row  →  square image  →  action bar  →  likes  →  caption
class _PostShimmer extends StatelessWidget {
  const _PostShimmer();
  @override
  Widget build(BuildContext context) {
    final imageSize = MediaQuery.of(context).size.width; // square 1:1
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(children: [
            Container(
              width: 32, height: 32,
              decoration: const BoxDecoration(
                color: Colors.white, shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 10),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(width: 120, height: 11, color: Colors.white),
              const SizedBox(height: 4),
              Container(width: 80, height: 9, color: Colors.white),
            ]),
          ]),
        ),
        // Square image
        Container(width: double.infinity, height: imageSize, color: Colors.white),
        // Action bar
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
          child: Row(children: [
            Container(width: 24, height: 24, color: Colors.white),
            const SizedBox(width: 16),
            Container(width: 24, height: 24, color: Colors.white),
            const SizedBox(width: 16),
            Container(width: 24, height: 24, color: Colors.white),
            const Spacer(),
            Container(width: 24, height: 24, color: Colors.white),
          ]),
        ),
        // Likes
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
          child: Container(width: 80, height: 11, color: Colors.white),
        ),
        // Caption
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 5, 12, 0),
          child: Container(width: 260, height: 11, color: Colors.white),
        ),
        const SizedBox(height: 5),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Container(width: 160, height: 10, color: Colors.white),
        ),
        const SizedBox(height: 14),
      ],
    );
  }
}

/// Pagination footer shimmer — one post skeleton.
class ShimmerPaginationFooter extends StatelessWidget {
  const ShimmerPaginationFooter({super.key});
  @override
  Widget build(BuildContext context) {
    final imageSize = MediaQuery.of(context).size.width;
    return Shimmer.fromColors(
      baseColor: AppColors.shimmerBase,
      highlightColor: AppColors.shimmerHighlight,
      child: Column(children: [
        Container(width: double.infinity, height: imageSize, color: Colors.white),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 14),
          child: Container(width: 80, height: 11, color: Colors.white),
        ),
      ]),
    );
  }
}