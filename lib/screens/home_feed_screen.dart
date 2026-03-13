// lib/screens/home_feed_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/feed_provider.dart';
import '../../utils/constants.dart';
import '../../widgets/instagram_app_bar.dart';
import '../../widgets/post_card.dart';
import '../../widgets/shimmer_feed.dart';
import '../../widgets/stories_tray.dart';

class HomeFeedScreen extends ConsumerStatefulWidget {
  const HomeFeedScreen({super.key});

  @override
  ConsumerState<HomeFeedScreen> createState() => _HomeFeedScreenState();
}

class _HomeFeedScreenState extends ConsumerState<HomeFeedScreen> {
  final _scrollController = ScrollController();
  // Tracks the post whose snackbar is shown (to avoid stacking)
  ScaffoldMessengerState? _messenger;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _messenger = ScaffoldMessenger.of(context);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  // ── Infinite scroll trigger ───────────────────────────────────────────────

  void _onScroll() {
    final feedState = ref.read(feedProvider);
    if (feedState.isLoadingMore || feedState.hasReachedEnd) return;

    final maxScroll = _scrollController.position.maxScrollExtent;
    final current = _scrollController.offset;

    // Trigger when 2 posts (~800 px) from the bottom
    if (current >= maxScroll - 800) {
      ref.read(feedProvider.notifier).loadMore();
    }
  }

  // ── Snackbar for unimplemented actions ────────────────────────────────────

  void _showUnimplementedSnackbar() {
    _messenger?.clearSnackBars();
    _messenger?.showSnackBar(
      SnackBar(
        content: const Text(
          'This feature is not available in the demo.',
          style: TextStyle(color: Colors.white, fontSize: 13),
        ),
        backgroundColor: const Color(0xFF262626),
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        duration: const Duration(seconds: 3),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      ),
    );
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: InstagramAppBar(
        onNotificationsTap: _showUnimplementedSnackbar,
        onMessagesTap: _showUnimplementedSnackbar,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    final feedState = ref.watch(feedProvider);
    final storiesAsync = ref.watch(storiesProvider);

    // Initial loading — full shimmer
    if (feedState.isLoadingInitial) {
      return const ShimmerFeed();
    }

    // Error state
    if (feedState.error != null && feedState.posts.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off, size: 48, color: Colors.grey),
            const SizedBox(height: 12),
            const Text('Something went wrong.',
                style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => ref.read(feedProvider.notifier).refresh(),
              child: const Text('Try again'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => ref.read(feedProvider.notifier).refresh(),
      color: Colors.black,
      child: CustomScrollView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        slivers: [
          // Stories tray
          SliverToBoxAdapter(
            child: storiesAsync.when(
              data: (stories) => Column(
                children: [
                  StoriesTray(stories: stories),
                  const Divider(height: 1, color: AppColors.divider),
                ],
              ),
              loading: () => _buildStoriesShimmerSliver(),
              error: (_, __) => const SizedBox.shrink(),
            ),
          ),

          // Post list
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                if (index < feedState.posts.length) {
                  final post = feedState.posts[index];
                  return Column(
                    children: [
                      PostCard(
                        key: ValueKey(post.id),
                        post: post,
                        onLike: () =>
                            ref.read(feedProvider.notifier).toggleLike(post.id),
                        onSave: () =>
                            ref.read(feedProvider.notifier).toggleSave(post.id),
                        onUnimplementedAction: _showUnimplementedSnackbar,
                      ),
                      const Divider(height: 1, color: AppColors.divider),
                    ],
                  );
                }

                // Pagination footer
                if (feedState.isLoadingMore) {
                  return const ShimmerPaginationFooter();
                }

                if (feedState.hasReachedEnd) {
                  return const _EndOfFeedWidget();
                }

                return const SizedBox.shrink();
              },
              childCount: feedState.posts.length + 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStoriesShimmerSliver() {
    // Simple placeholder while stories load
    return Container(
      height: 104,
      color: Colors.white,
    );
  }
}

// ---------------------------------------------------------------------------
// End-of-feed "You're all caught up" widget
// ---------------------------------------------------------------------------

class _EndOfFeedWidget extends StatelessWidget {
  const _EndOfFeedWidget();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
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
