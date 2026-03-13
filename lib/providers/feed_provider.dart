// lib/providers/feed_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/post_model.dart';
import '../services/post_repository.dart';

// ---------------------------------------------------------------------------
// Repository provider (singleton)
// ---------------------------------------------------------------------------

final postRepositoryProvider = Provider<IPostRepository>(
  (_) => PostRepository(),
);

// ---------------------------------------------------------------------------
// Stories provider
// ---------------------------------------------------------------------------

final storiesProvider = FutureProvider<List<StoryModel>>((ref) {
  return ref.read(postRepositoryProvider).fetchStories();
});

// ---------------------------------------------------------------------------
// Feed state
// ---------------------------------------------------------------------------

class FeedState {
  final List<PostModel> posts;
  final bool isLoadingInitial;
  final bool isLoadingMore;
  final bool hasReachedEnd;
  final int currentPage;
  final String? error;

  const FeedState({
    this.posts = const [],
    this.isLoadingInitial = true,
    this.isLoadingMore = false,
    this.hasReachedEnd = false,
    this.currentPage = 0,
    this.error,
  });

  FeedState copyWith({
    List<PostModel>? posts,
    bool? isLoadingInitial,
    bool? isLoadingMore,
    bool? hasReachedEnd,
    int? currentPage,
    String? error,
  }) {
    return FeedState(
      posts: posts ?? this.posts,
      isLoadingInitial: isLoadingInitial ?? this.isLoadingInitial,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasReachedEnd: hasReachedEnd ?? this.hasReachedEnd,
      currentPage: currentPage ?? this.currentPage,
      error: error,
    );
  }
}

// ---------------------------------------------------------------------------
// Feed notifier  (Riverpod v2: Notifier<T>)
// ---------------------------------------------------------------------------

class FeedNotifier extends Notifier<FeedState> {
  static const _pageSize = 10;

  IPostRepository get _repository => ref.read(postRepositoryProvider);

  @override
  FeedState build() {
    Future.microtask(_loadInitial);
    return const FeedState();
  }

  Future<void> _loadInitial() async {
    try {
      final posts =
          await _repository.fetchPosts(page: 1, pageSize: _pageSize);
      state = state.copyWith(
        posts: posts,
        isLoadingInitial: false,
        currentPage: 1,
      );
    } catch (e) {
      state = state.copyWith(
        isLoadingInitial: false,
        error: e.toString(),
      );
    }
  }

  Future<void> loadMore() async {
    if (state.isLoadingMore || state.hasReachedEnd) return;

    state = state.copyWith(isLoadingMore: true);

    try {
      final nextPage = state.currentPage + 1;
      final newPosts = await _repository.fetchPosts(
        page: nextPage,
        pageSize: _pageSize,
      );

      // For demo purposes, stop after page 5 (50 posts)
      if (nextPage >= 5) {
        state = state.copyWith(
          posts: [...state.posts, ...newPosts],
          isLoadingMore: false,
          hasReachedEnd: true,
          currentPage: nextPage,
        );
        return;
      }

      state = state.copyWith(
        posts: [...state.posts, ...newPosts],
        isLoadingMore: false,
        currentPage: nextPage,
      );
    } catch (e) {
      state = state.copyWith(isLoadingMore: false, error: e.toString());
    }
  }

  void toggleLike(String postId) {
    state = state.copyWith(
      posts: state.posts.map((p) {
        if (p.id != postId) return p;
        final nowLiked = !p.isLiked;
        return p.copyWith(
          isLiked: nowLiked,
          likeCount: nowLiked ? p.likeCount + 1 : p.likeCount - 1,
        );
      }).toList(),
    );
  }

  void toggleSave(String postId) {
    state = state.copyWith(
      posts: state.posts.map((p) {
        if (p.id != postId) return p;
        return p.copyWith(isSaved: !p.isSaved);
      }).toList(),
    );
  }

  Future<void> refresh() async {
    state = const FeedState();
    await _loadInitial();
  }
}

// ---------------------------------------------------------------------------
// Provider exposure  (NotifierProvider for Riverpod v2)
// ---------------------------------------------------------------------------

final feedProvider = NotifierProvider<FeedNotifier, FeedState>(
  FeedNotifier.new,
);