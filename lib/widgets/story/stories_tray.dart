// lib/widgets/story/stories_tray.dart

import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../models/story_model.dart';
import '../../utils/app_colors.dart';

/// Horizontal scrollable row of story bubbles.
class StoriesTray extends StatelessWidget {
  final List<StoryModel> stories;

  const StoriesTray({super.key, required this.stories});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 104,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        // +1 for the "Your story" item prepended at index 0
        itemCount: stories.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) return const YourStoryItem();
          return StoryItem(story: stories[index - 1]);
        },
      ),
    );
  }
}

/// The first item: the logged-in user's own story bubble with a "+" badge.
class YourStoryItem extends StatelessWidget {
  const YourStoryItem({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
      child: Column(
        children: [
          Stack(children: [
            Container(
              width: 56, height: 56,
              decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.grey[200]),
              child: ClipOval(
                child: CachedNetworkImage(
                  imageUrl: 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150',
                  fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => const Icon(Icons.person, size: 32),
                ),
              ),
            ),
            Positioned(
              bottom: 0, right: 0,
              child: Container(
                width: 18, height: 18,
                decoration: BoxDecoration(
                  color: AppColors.igBlue,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 1.5),
                ),
                child: const Icon(Icons.add, size: 11, color: Colors.white),
              ),
            ),
          ]),
          const SizedBox(height: 5),
          const SizedBox(
            width: 64,
            child: Text(
              'Your story',
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11, color: AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

/// A single story bubble for another user.
class StoryItem extends StatelessWidget {
  final StoryModel story;

  const StoryItem({super.key, required this.story});

  @override
  Widget build(BuildContext context) {
    final hasSeen = story.user.hasSeenStory;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
      child: Column(children: [
        // Gradient ring (unseen) or grey ring (seen)
        Container(
          width: 60, height: 60,
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: hasSeen
                ? null
                : const LinearGradient(
                    begin: Alignment.bottomLeft,
                    end: Alignment.topRight,
                    colors: [
                      AppColors.storyGradientStart,
                      AppColors.storyGradientMid,
                      AppColors.storyGradientEnd,
                    ],
                  ),
            color: hasSeen ? AppColors.divider : null,
          ),
          child: Container(
            decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white),
            padding: const EdgeInsets.all(2),
            child: ClipOval(
              child: CachedNetworkImage(
                imageUrl: story.user.avatarUrl,
                width: 52, height: 52, fit: BoxFit.cover,
                placeholder: (_, __) => Container(color: AppColors.shimmerBase),
                errorWidget: (_, __, ___) => Container(
                  color: AppColors.shimmerBase,
                  child: const Icon(Icons.person),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 5),
        SizedBox(
          width: 64,
          child: Text(
            story.user.username,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11, color: AppColors.textPrimary),
          ),
        ),
      ]),
    );
  }
}
