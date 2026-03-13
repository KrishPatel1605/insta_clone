// lib/utils/constants.dart

import 'package:flutter/material.dart';

class AppColors {
  static const background = Color(0xFFFFFFFF);
  static const divider = Color(0xFFDBDBDB);
  static const textPrimary = Color(0xFF000000);
  static const textSecondary = Color(0xFF737373);
  static const liked = Color(0xFFED4956);
  static const storyGradientStart = Color(0xFFFCAF45);
  static const storyGradientMid = Color(0xFFDD2A7B);
  static const storyGradientEnd = Color(0xFF8134AF);
  static const shimmerBase = Color(0xFFEBEBF4);
  static const shimmerHighlight = Color(0xFFF4F4F4);
}

class AppTextStyles {
  static const usernameBold = TextStyle(
    fontFamily: 'sans-serif',
    fontWeight: FontWeight.w700,
    fontSize: 13,
    color: AppColors.textPrimary,
  );

  static const usernameNormal = TextStyle(
    fontWeight: FontWeight.w400,
    fontSize: 13,
    color: AppColors.textPrimary,
  );

  static const caption = TextStyle(
    fontWeight: FontWeight.w400,
    fontSize: 14,
    color: AppColors.textPrimary,
    height: 1.4,
  );

  static const likesCount = TextStyle(
    fontWeight: FontWeight.w700,
    fontSize: 14,
    color: AppColors.textPrimary,
  );

  static const secondary = TextStyle(
    fontWeight: FontWeight.w400,
    fontSize: 12,
    color: AppColors.textSecondary,
  );

  static const location = TextStyle(
    fontWeight: FontWeight.w400,
    fontSize: 11,
    color: AppColors.textPrimary,
  );
}

// lib/utils/format_helpers.dart

String formatCount(int count) {
  if (count >= 1000000) {
    return '${(count / 1000000).toStringAsFixed(1)}M';
  } else if (count >= 1000) {
    return '${(count / 1000).toStringAsFixed(1)}K';
  }
  return count.toString();
}
