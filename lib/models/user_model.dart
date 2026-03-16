// lib/models/user_model.dart

/// Represents a single Instagram user.
/// Immutable — all fields are final, constructor is const.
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
