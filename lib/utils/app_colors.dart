// lib/utils/app_colors.dart

import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Feed background (light mode)
  static const Color background        = Color(0xFFFFFFFF);
  static const Color divider           = Color(0xFFDBDBDB);

  // Text
  static const Color textPrimary       = Color(0xFF000000);
  static const Color textSecondary     = Color(0xFF737373);
  static const Color textOnImage       = Color(0xFFFFFFFF);

  // Interactions
  static const Color liked             = Color(0xFFED4956);
  static const Color igBlue            = Color(0xFF0095F6);

  // Story ring gradient
  static const Color storyGradientStart = Color(0xFFFCAF45);
  static const Color storyGradientMid  = Color(0xFFDD2A7B);
  static const Color storyGradientEnd  = Color(0xFF8134AF);

  // Shimmer
  static const Color shimmerBase       = Color(0xFFEBEBF4);
  static const Color shimmerHighlight  = Color(0xFFF4F4F4);

  // Misc
  static const Color snackbarBg        = Color(0xFF262626);
  static const Color overlayDark       = Color(0x80000000); // 50% black
  static const Color sponsoredLabel    = Color(0xFFFFB800); // amber gold
}