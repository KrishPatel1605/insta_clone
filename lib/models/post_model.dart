// lib/models/post_model.dart

import 'user_model.dart';

/// Represents a single feed post.
///
/// [isLiked] and [isSaved] are the only non-final fields because
/// they change via user interaction and must survive copyWith.
/// All other data is immutable after construction.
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
