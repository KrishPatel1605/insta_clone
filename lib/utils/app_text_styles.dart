// lib/utils/app_text_styles.dart

import 'package:flutter/material.dart';
import 'app_colors.dart';

/// All text styles used across the feed.
/// Every style is `const` so Flutter reuses the same object instance.
class AppTextStyles {
  AppTextStyles._();

  static const TextStyle usernameBold = TextStyle(
    fontWeight: FontWeight.w700,
    fontSize: 13,
    color: AppColors.textPrimary,
  );

  static const TextStyle usernameNormal = TextStyle(
    fontWeight: FontWeight.w400,
    fontSize: 13,
    color: AppColors.textPrimary,
  );

  static const TextStyle caption = TextStyle(
    fontWeight: FontWeight.w400,
    fontSize: 14,
    color: AppColors.textPrimary,
    height: 1.4,
  );

  static const TextStyle likesCount = TextStyle(
    fontWeight: FontWeight.w700,
    fontSize: 14,
    color: AppColors.textPrimary,
  );

  static const TextStyle secondary = TextStyle(
    fontWeight: FontWeight.w400,
    fontSize: 12,
    color: AppColors.textSecondary,
  );

  static const TextStyle location = TextStyle(
    fontWeight: FontWeight.w400,
    fontSize: 11,
    color: AppColors.textPrimary,
  );
}
