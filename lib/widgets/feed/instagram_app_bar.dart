// lib/widgets/feed/instagram_app_bar.dart

import 'package:flutter/material.dart';

/// Instagram home app bar (2025 light mode):
///   [+]   Instagram   ♡
///
/// Left  : add/new-post icon
/// Center: bold "Instagram" wordmark (not script — plain bold sans)
/// Right : heart notifications
class InstagramAppBar extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback onNewPostTap;
  final VoidCallback onNotificationsTap;

  const InstagramAppBar({
    super.key,
    required this.onNewPostTap,
    required this.onNotificationsTap,
  });

  @override
  Size get preferredSize => const Size.fromHeight(48);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0.5,
      surfaceTintColor: Colors.white,
      leading: IconButton(
        onPressed: onNewPostTap,
        icon: const Icon(Icons.add_box_outlined, size: 26, color: Colors.black),
        splashRadius: 20,
      ),
      title: const Text(
        'Instagram',
        style: TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 24,
          color: Colors.black,
          letterSpacing: -0.3,
        ),
      ),
      centerTitle: true,
      actions: [
        IconButton(
          onPressed: onNotificationsTap,
          icon: const Icon(Icons.favorite_border, size: 26, color: Colors.black),
          splashRadius: 20,
        ),
        const SizedBox(width: 4),
      ],
    );
  }
}