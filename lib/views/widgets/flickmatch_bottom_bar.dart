import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../controllers/app_flow_controller.dart';

class FlickmatchBottomBar extends ConsumerWidget {
  const FlickmatchBottomBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeStage = ref.watch(appFlowProvider);

    void openStage(AppStage stage) {
      Navigator.of(context).popUntil((route) => route.isFirst);
      final controller = ref.read(appFlowProvider.notifier);
      switch (stage) {
        case AppStage.swipe:
          controller.showSwipe();
        case AppStage.loading:
          controller.showLoading();
        case AppStage.results:
          controller.showResults();
        case AppStage.watchlist:
          controller.showWatchlist();
        case AppStage.profile:
          controller.showProfile();
      }
    }

    return Container(
      height: 84,
      decoration: const BoxDecoration(
        color: Color(0xFF191919),
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: [
                  Expanded(
                    child: _BottomItem(
                      icon: Icons.home_outlined,
                      label: 'Home',
                      isActive: activeStage == AppStage.swipe,
                      onTap: () => openStage(AppStage.swipe),
                    ),
                  ),
                  Expanded(
                    child: _BottomItem(
                      icon: Icons.search,
                      label: 'Discover',
                      isActive: activeStage == AppStage.results,
                      onTap: () => openStage(AppStage.results),
                    ),
                  ),
                  SizedBox(width: 72),
                  Expanded(
                    child: _BottomItem(
                      icon: Icons.favorite_border,
                      label: 'Library',
                      isActive: activeStage == AppStage.watchlist,
                      onTap: () => openStage(AppStage.watchlist),
                    ),
                  ),
                  Expanded(
                    child: _BottomItem(
                      icon: Icons.person_outline,
                      label: 'Profile',
                      isActive: activeStage == AppStage.profile,
                      onTap: () => openStage(AppStage.profile),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: -26,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                width: 78,
                height: 78,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8E1CF),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 5),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.12),
                      blurRadius: 18,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.add,
                  size: 36,
                  color: Color(0xFF5C564C),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomItem extends StatelessWidget {
  const _BottomItem({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = isActive
        ? Colors.white
        : Colors.white.withValues(alpha: 0.27);

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(top: 11),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 27),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
