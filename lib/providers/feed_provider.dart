// lib/providers/feed_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/post_model.dart';
import '../models/story_model.dart';
import '../services/post_repository.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Repository provider  (singleton for the app lifetime)
// ─────────────────────────────────────────────────────────────────────────────

final postRepositoryProvider = Provider<IPostRepository>(
  (_) => PostRepository(),
);

// ─────────────────────────────────────────────────────────────────────────────
// Stories provider  (FutureProvider — auto-manages loading/data/error)
// ─────────────────────────────────────────────────────────────────────────────

final storiesProvider = FutureProvider<List<StoryModel>>((ref) {
  return ref.read(postRepositoryProvider).fetchStories();
});

// ─────────────────────────────────────────────────────────────────────────────
// Feed state  (immutable value object — never mutate directly)
// ─────────────────────────────────────────────────────────────────────────────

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

// ─────────────────────────────────────────────────────────────────────────────
// Feed notifier  (Riverpod v2 Notifier<T>)
// ─────────────────────────────────────────────────────────────────────────────

class FeedNotifier extends Notifier<FeedState> {
  static const _pageSize = 10;

  IPostRepository get _repo => ref.read(postRepositoryProvider);

  @override
  FeedState build() {
    // Defer first load until after build() returns — can't set state inside build()
    Future.microtask(_loadInitial);
    return const FeedState();
  }

  Future<void> _loadInitial() async {
    try {
      final posts = await _repo.fetchPosts(page: 1, pageSize: _pageSize);
      state = state.copyWith(
        posts: posts,
        isLoadingInitial: false,
        currentPage: 1,
      );
    } catch (e) {
      state = state.copyWith(isLoadingInitial: false, error: e.toString());
    }
  }

  Future<void> loadMore() async {
    if (state.isLoadingMore || state.hasReachedEnd) return;
    state = state.copyWith(isLoadingMore: true);
    try {
      final nextPage = state.currentPage + 1;
      final newPosts = await _repo.fetchPosts(page: nextPage, pageSize: _pageSize);

      // Stop after page 5 (50 posts) for demo purposes
      state = state.copyWith(
        posts: [...state.posts, ...newPosts],
        isLoadingMore: false,
        hasReachedEnd: nextPage >= 5,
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

// ─────────────────────────────────────────────────────────────────────────────
// Public provider
// ─────────────────────────────────────────────────────────────────────────────

final feedProvider = NotifierProvider<FeedNotifier, FeedState>(
  FeedNotifier.new,
);
