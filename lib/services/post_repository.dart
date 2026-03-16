// lib/services/post_repository.dart

import '../models/post_model.dart';
import '../models/story_model.dart';
import '../models/user_model.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Mock image/user data (Unsplash public CDN – no auth required)
// ─────────────────────────────────────────────────────────────────────────────

const _images = [
  'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=800',
  'https://images.unsplash.com/photo-1469474968028-56623f02e42e?w=800',
  'https://images.unsplash.com/photo-1447752875215-b2761acb3c5d?w=800',
  'https://images.unsplash.com/photo-1433086966358-54859d0ed716?w=800',
  'https://images.unsplash.com/photo-1501854140801-50d01698950b?w=800',
  'https://images.unsplash.com/photo-1518020382113-a7e8fc38eac9?w=800',
  'https://images.unsplash.com/photo-1475924156734-496f6cac6ec1?w=800',
  'https://images.unsplash.com/photo-1490750967868-88df5691cc31?w=800',
  'https://images.unsplash.com/photo-1465146344425-f00d5f5c8f07?w=800',
  'https://images.unsplash.com/photo-1470770841072-f978cf4d019e?w=800',
  'https://images.unsplash.com/photo-1519681393784-d120267933ba?w=800',
  'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=800',
  'https://images.unsplash.com/photo-1500534314209-a25ddb2bd429?w=800',
  'https://images.unsplash.com/photo-1499678329028-101435549a4e?w=800',
  'https://images.unsplash.com/photo-1484821582734-6c6c9f99a672?w=800',
  'https://images.unsplash.com/photo-1528360983277-13d401cdc186?w=800',
  'https://images.unsplash.com/photo-1488646953014-85cb44e25828?w=800',
  'https://images.unsplash.com/photo-1506197603052-3cc9c3a201bd?w=800',
  'https://images.unsplash.com/photo-1476514525535-07fb3b4ae5f1?w=800',
  'https://images.unsplash.com/photo-1504280390367-361c6d9f38f4?w=800',
];

const _avatars = [
  'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=150',
  'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150',
  'https://images.unsplash.com/photo-1527980965255-d3b416303d12?w=150',
  'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=150',
  'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=150',
  'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150',
  'https://images.unsplash.com/photo-1463453091185-61582044d556?w=150',
  'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=150',
];

const _usernames = [
  'adventure_soul', 'nature_vibes', 'wanderlust_ai', 'peak_explorer',
  'coastal_dreams', 'urban_tales',  'forest_echoes', 'sunrise_chaser',
];

const _displayNames = [
  'Aria Thompson', 'Marco Silva', 'Luna Park',   'Jake Rivers',
  'Sofia Chen',   'Ethan Moore', 'Isla Grant',  'Noah Kim',
];

const _captions = [
  'Lost in the mountains 🏔️ Every summit tells a story. #adventure #mountains #travel',
  'Golden hour never gets old 🌅 Chasing light, collecting moments. #sunset #photography',
  'The ocean has a way of making everything better 🌊 #beach #ocean #peace',
  'Into the wild 🌲 Nature is the best therapist. #nature #forest #hiking',
  'New city, new stories ✨ Every street corner has a secret. #travel #citylife',
  'Weekend mode: ON 🏕️ Nothing beats fresh air and good company. #camping #weekend',
  'Colors of the earth 🌈 This world is endlessly beautiful. #landscape #photography',
  'Somewhere between here and there 🗺️ Still exploring. #wanderlust #adventure',
];

const _locations = [
  'Swiss Alps, Switzerland', 'Santorini, Greece', 'Bali, Indonesia',
  'Patagonia, Argentina',   null,                 'Iceland',
  'New Zealand',            null,
];

// ─────────────────────────────────────────────────────────────────────────────
// Repository interface — depend on this, not the concrete class
// ─────────────────────────────────────────────────────────────────────────────

abstract class IPostRepository {
  Future<List<PostModel>> fetchPosts({int page = 1, int pageSize = 10});
  Future<List<StoryModel>> fetchStories();
}

// ─────────────────────────────────────────────────────────────────────────────
// Mock implementation — swap for RealPostRepository in production
// ─────────────────────────────────────────────────────────────────────────────

class PostRepository implements IPostRepository {
  /// Monotonically increasing counter ensures unique IDs across pages.
  static int _postIdCounter = 0;

  UserModel _makeUser(int index) {
    final i = index % _usernames.length;
    return UserModel(
      id: 'user_$i',
      username: _usernames[i],
      displayName: _displayNames[i],
      avatarUrl: _avatars[i % _avatars.length],
      isVerified: i % 3 == 0,
      hasStory: i % 2 == 0,
      hasSeenStory: i % 5 == 0,
    );
  }

  PostModel _makePost(int seed) {
    _postIdCounter++;
    // Every 3rd post is a carousel (2–4 images)
    final isCarousel = seed % 3 == 0;
    final imageCount = isCarousel ? (2 + seed % 3) : 1;
    final imageUrls = List.generate(
      imageCount,
      (j) => _images[(seed + j) % _images.length],
    );

    return PostModel(
      id: 'post_${_postIdCounter}_$seed',
      user: _makeUser(seed),
      imageUrls: imageUrls,
      caption: _captions[seed % _captions.length],
      likeCount: 1000 + seed * 137,
      commentCount: 20 + seed * 7,
      createdAt: DateTime.now().subtract(Duration(hours: seed * 2 + 1)),
      location: _locations[seed % _locations.length],
      isLiked: seed % 7 == 0,
      isSaved: seed % 11 == 0,
    );
  }

  @override
  Future<List<PostModel>> fetchPosts({
    int page = 1,
    int pageSize = 10,
  }) async {
    // Simulate 1.5 s network latency so shimmer state is visible
    await Future.delayed(const Duration(milliseconds: 1500));
    final offset = (page - 1) * pageSize;
    return List.generate(pageSize, (i) => _makePost(offset + i));
  }

  @override
  Future<List<StoryModel>> fetchStories() async {
    await Future.delayed(const Duration(milliseconds: 800));
    return List.generate(
      12,
      (i) => StoryModel(id: 'story_$i', user: _makeUser(i)),
    );
  }
}
