// lib/widgets/instagram_app_bar.dart

import 'package:flutter/material.dart';

class InstagramAppBar extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback onNotificationsTap;
  final VoidCallback onMessagesTap;

  const InstagramAppBar({
    super.key,
    required this.onNotificationsTap,
    required this.onMessagesTap,
  });

  @override
  Size get preferredSize => const Size.fromHeight(44);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0.5,
      surfaceTintColor: Colors.white,
      titleSpacing: 16,
      title: _InstagramLogo(),
      actions: [
        IconButton(
          onPressed: onNotificationsTap,
          icon: const Icon(Icons.favorite_border, size: 26),
          color: Colors.black,
          splashRadius: 20,
        ),
        IconButton(
          onPressed: onMessagesTap,
          icon: const Icon(Icons.send_outlined, size: 26),
          color: Colors.black,
          splashRadius: 20,
        ),
        const SizedBox(width: 4),
      ],
    );
  }
}

class _InstagramLogo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (bounds) => const LinearGradient(
        colors: [
          Color(0xFFF58529),
          Color(0xFFDD2A7B),
          Color(0xFF8134AF),
        ],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ).createShader(bounds),
      child: const Text(
        'Instagram',
        style: TextStyle(
          fontFamily: 'sans-serif',
          fontWeight: FontWeight.w700,
          fontSize: 24,
          color: Colors.white, // masked by shader
          letterSpacing: -0.5,
        ),
      ),
    );
  }
}
