// lib/widgets/feed/bottom_nav_bar.dart

import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';

/// Latest Instagram bottom nav (5 items):
///   Home · Reels · Send (badge) · Search · Profile
class InstagramBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final String profileAvatarUrl;
  final int messageCount;

  const InstagramBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.profileAvatarUrl = '',
    this.messageCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFDBDBDB), width: 0.5)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _NavItem(
            icon: Icons.home,
            outlinedIcon: Icons.home_outlined,
            isSelected: currentIndex == 0,
            onTap: () => onTap(0),
          ),
          _NavItem(
            icon: Icons.smart_display,
            outlinedIcon: Icons.smart_display_outlined,
            isSelected: currentIndex == 1,
            onTap: () => onTap(1),
          ),
          // Send with optional badge
          _BadgedNavItem(
            icon: Icons.send,
            outlinedIcon: Icons.send_outlined,
            isSelected: currentIndex == 2,
            badgeCount: messageCount,
            onTap: () => onTap(2),
          ),
          _NavItem(
            icon: Icons.search,
            outlinedIcon: Icons.search,
            isSelected: currentIndex == 3,
            onTap: () => onTap(3),
          ),
          // Profile avatar
          _ProfileNavItem(
            avatarUrl: profileAvatarUrl,
            isSelected: currentIndex == 4,
            onTap: () => onTap(4),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData outlinedIcon;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.outlinedIcon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 48,
        height: 48,
        child: Icon(
          isSelected ? icon : outlinedIcon,
          size: 26,
          color: Colors.black,
        ),
      ),
    );
  }
}

class _BadgedNavItem extends StatelessWidget {
  final IconData icon;
  final IconData outlinedIcon;
  final bool isSelected;
  final int badgeCount;
  final VoidCallback onTap;

  const _BadgedNavItem({
    required this.icon,
    required this.outlinedIcon,
    required this.isSelected,
    required this.badgeCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 48,
        height: 48,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(
              isSelected ? icon : outlinedIcon,
              size: 26,
              color: Colors.black,
            ),
            if (badgeCount > 0)
              Positioned(
                right: 4,
                top: 6,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    badgeCount > 99 ? '99+' : '$badgeCount',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ProfileNavItem extends StatelessWidget {
  final String avatarUrl;
  final bool isSelected;
  final VoidCallback onTap;

  const _ProfileNavItem({
    required this.avatarUrl,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 48,
        height: 48,
        child: Center(
          child: Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: isSelected
                  ? Border.all(color: Colors.black, width: 2)
                  : null,
            ),
            child: ClipOval(
              child: avatarUrl.isNotEmpty
                  ? Image.network(
                      avatarUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          const ColoredBox(color: AppColors.shimmerBase),
                    )
                  : const ColoredBox(color: AppColors.shimmerBase),
            ),
          ),
        ),
      ),
    );
  }
}