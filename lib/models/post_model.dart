// lib/models/post_model.dart

class PostModel {
  final String id;
  final UserModel user;
  final List<String> imageUrls;
  final String caption;
  final int likeCount;
  final int commentCount;
  final DateTime createdAt;
  final String? location;
  bool isLiked;
  bool isSaved;

  PostModel({
    required this.id,
    required this.user,
    required this.imageUrls,
    required this.caption,
    required this.likeCount,
    required this.commentCount,
    required this.createdAt,
    this.location,
    this.isLiked = false,
    this.isSaved = false,
  });

  PostModel copyWith({
    bool? isLiked,
    bool? isSaved,
    int? likeCount,
  }) {
    return PostModel(
      id: id,
      user: user,
      imageUrls: imageUrls,
      caption: caption,
      likeCount: likeCount ?? this.likeCount,
      commentCount: commentCount,
      createdAt: createdAt,
      location: location,
      isLiked: isLiked ?? this.isLiked,
      isSaved: isSaved ?? this.isSaved,
    );
  }
}

class UserModel {
  final String id;
  final String username;
  final String displayName;
  final String avatarUrl;
  final bool isVerified;
  final bool hasStory;
  final bool hasSeenStory;

  const UserModel({
    required this.id,
    required this.username,
    required this.displayName,
    required this.avatarUrl,
    this.isVerified = false,
    this.hasStory = false,
    this.hasSeenStory = false,
  });
}

class StoryModel {
  final String id;
  final UserModel user;

  const StoryModel({
    required this.id,
    required this.user,
  });
}
