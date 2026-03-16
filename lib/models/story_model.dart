// lib/models/story_model.dart

import 'user_model.dart';

/// Represents a single story in the stories tray.
class StoryModel {
  final String id;
  final UserModel user;

  const StoryModel({
    required this.id,
    required this.user,
  });
}
