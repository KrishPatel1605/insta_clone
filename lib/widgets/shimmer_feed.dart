// lib/widgets/shimmer_feed.dart

import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../utils/constants.dart';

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
            // Stories shimmer
            _buildStoriesShimmer(),
            const Divider(height: 1, color: AppColors.divider),
            // Posts shimmer
            ...List.generate(2, (_) => _buildPostShimmer()),
          ],
        ),
      ),
    );
  }

  Widget _buildStoriesShimmer() {
    return SizedBox(
      height: 104,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        itemCount: 8,
        itemBuilder: (_, i) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Column(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                width: 48,
                height: 9,
                color: Colors.white,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPostShimmer() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(width: 120, height: 11, color: Colors.white),
                  const SizedBox(height: 5),
                  Container(width: 80, height: 9, color: Colors.white),
                ],
              ),
            ],
          ),
        ),
        // Image
        Container(
          width: double.infinity,
          height: 375,
          color: Colors.white,
        ),
        // Action bar
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              Container(width: 24, height: 24, color: Colors.white),
              const SizedBox(width: 16),
              Container(width: 24, height: 24, color: Colors.white),
              const SizedBox(width: 16),
              Container(width: 24, height: 24, color: Colors.white),
              const Spacer(),
              Container(width: 24, height: 24, color: Colors.white),
            ],
          ),
        ),
        // Likes
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Container(width: 100, height: 11, color: Colors.white),
        ),
        const SizedBox(height: 6),
        // Caption
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Container(width: 260, height: 11, color: Colors.white),
        ),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Container(width: 180, height: 11, color: Colors.white),
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}

// Small inline shimmer for pagination footer
class ShimmerPaginationFooter extends StatelessWidget {
  const ShimmerPaginationFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.shimmerBase,
      highlightColor: AppColors.shimmerHighlight,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          children: [
            const Divider(height: 1, color: AppColors.divider),
            const SizedBox(height: 16),
            Container(
              width: 120,
              height: 12,
              color: Colors.white,
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              height: 375,
              color: Colors.white,
            ),
          ],
        ),
      ),
    );
  }
}
