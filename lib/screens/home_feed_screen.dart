// lib/screens/home_feed_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/feed_provider.dart';
import '../utils/app_colors.dart';
import '../widgets/feed/bottom_nav_bar.dart';
import '../widgets/feed/end_of_feed_widget.dart';
import '../widgets/feed/instagram_app_bar.dart';
import '../widgets/feed/shimmer_feed.dart';
import '../widgets/post/post_card.dart';
import '../widgets/story/stories_tray.dart';

class HomeFeedScreen extends ConsumerStatefulWidget {
  const HomeFeedScreen({super.key});

  @override
  ConsumerState<HomeFeedScreen> createState() => _HomeFeedScreenState();
}

class _HomeFeedScreenState extends ConsumerState<HomeFeedScreen> {
  final _scrollController = ScrollController();
  ScaffoldMessengerState? _messenger;
  int _navIndex = 0;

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

  // ── Infinite scroll ───────────────────────────────────────────────────────

  void _onScroll() {
    final state = ref.read(feedProvider);
    if (state.isLoadingMore || state.hasReachedEnd) return;
    final max = _scrollController.position.maxScrollExtent;
    if (_scrollController.offset >= max - 800) {
      ref.read(feedProvider.notifier).loadMore();
    }
  }

  // ── Snackbar ──────────────────────────────────────────────────────────────

  void _showSnackbar() {
    _messenger?.clearSnackBars();
    _messenger?.showSnackBar(SnackBar(
      content: const Text(
        'This feature is not available in the demo.',
        style: TextStyle(color: Colors.white, fontSize: 13),
      ),
      backgroundColor: AppColors.snackbarBg,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      duration: const Duration(seconds: 3),
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
    ));
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: InstagramAppBar(
        onNewPostTap: _showSnackbar,
        onNotificationsTap: _showSnackbar,
      ),
      body: _buildBody(),
      bottomNavigationBar: InstagramBottomNavBar(
        currentIndex: _navIndex,
        messageCount: 3,
        profileAvatarUrl:
            'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150',
        onTap: (i) {
          if (i != 0) {
            _showSnackbar();
          } else {
            setState(() => _navIndex = i);
          }
        },
      ),
    );
  }

  Widget _buildBody() {
    final feedState = ref.watch(feedProvider);
    final storiesAsync = ref.watch(storiesProvider);

    if (feedState.isLoadingInitial) return const ShimmerFeed();

    if (feedState.error != null && feedState.posts.isEmpty) {
      return _ErrorView(
        onRetry: () => ref.read(feedProvider.notifier).refresh(),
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
              data: (stories) => Column(children: [
                StoriesTray(stories: stories),
                const Divider(height: 1, color: AppColors.divider),
              ]),
              loading: () => const SizedBox(
                height: 100,
                child: ColoredBox(color: Colors.white),
              ),
              error: (_, __) => const SizedBox.shrink(),
            ),
          ),

          // Post list
          SliverList(
            delegate: SliverChildBuilderDelegate(
              _buildItem,
              childCount: feedState.posts.length + 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget? _buildItem(BuildContext context, int index) {
    final feedState = ref.read(feedProvider);

    if (index < feedState.posts.length) {
      final post = feedState.posts[index];
      return Padding(
        // Slight vertical gap between cards (no horizontal padding — full bleed)
        padding: const EdgeInsets.only(bottom: 2),
        child: PostCard(
          key: ValueKey(post.id),
          post: post,
          onLike: () => ref.read(feedProvider.notifier).toggleLike(post.id),
          onSave: () => ref.read(feedProvider.notifier).toggleSave(post.id),
          onUnimplementedAction: _showSnackbar,
        ),
      );
    }

    if (feedState.isLoadingMore) return const ShimmerPaginationFooter();
    if (feedState.hasReachedEnd)  return const EndOfFeedWidget();
    return const SizedBox.shrink();
  }
}

// ── Error view ────────────────────────────────────────────────────────────

class _ErrorView extends StatelessWidget {
  final VoidCallback onRetry;
  const _ErrorView({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.wifi_off, size: 48, color: Colors.grey),
          const SizedBox(height: 12),
          const Text('Something went wrong.',
              style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 8),
          TextButton(onPressed: onRetry, child: const Text('Try again')),
        ],
      ),
    );
  }
}