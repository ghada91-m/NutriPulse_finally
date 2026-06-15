import 'package:flutter/material.dart';

import '../../home/screens/home_screen.dart';
import '../../ai_scan/screens/ai_scan_screen.dart';
import '../../dietary_plans/screens/my_plan_screen.dart';
import '../../progress/screens/progress_screen.dart';
import '../../profile/screens/profile_screen.dart';
import '../../../core/theme/app_theme.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int currentIndex = 0;

  final List<Widget> screens = [
    const HomeScreen(),
    const AiScanScreen(),
    const MyPlanScreen(),
    const ProgressScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;
    final scheme = Theme.of(context).colorScheme;

    // No explicit backgroundColor — scaffoldBackgroundColor from AppTheme drives it.
    return Scaffold(
      body: SafeArea(bottom: false, child: screens[currentIndex]),

      /// FLOATING AI BUTTON
      floatingActionButton: FloatingActionButton(
        backgroundColor: scheme.primary,
        elevation: 10,
        onPressed: () => setState(() => currentIndex = 1),
        child: const Icon(Icons.auto_awesome, color: Colors.white, size: 30),
      ),

      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,

      /// CUSTOM NAVIGATION
      bottomNavigationBar: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isCompact = constraints.maxWidth < 380;
            final horizontalMargin = isCompact ? 10.0 : 16.0;
            final horizontalPadding = isCompact ? 6.0 : 10.0;
            final centerGap = isCompact ? 58.0 : 68.0;

            return Container(
              margin: EdgeInsets.only(
                left: horizontalMargin,
                right: horizontalMargin,
                bottom: 16,
              ),
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: tokens.cardSurface,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                children: [
                  /// HOME
                  Expanded(
                    child: _NavItem(
                      icon: Icons.home_filled,
                      label: 'Home',
                      active: currentIndex == 0,
                      onTap: () => setState(() => currentIndex = 0),
                    ),
                  ),

                  /// MY PLAN
                  Expanded(
                    child: _NavItem(
                      icon: Icons.restaurant_menu,
                      label: 'My Plan',
                      active: currentIndex == 2,
                      onTap: () => setState(() => currentIndex = 2),
                    ),
                  ),

                  /// SPACE FOR FAB
                  SizedBox(width: centerGap),

                  /// PROGRESS
                  Expanded(
                    child: _NavItem(
                      icon: Icons.show_chart,
                      label: 'Trends',
                      active: currentIndex == 3,
                      onTap: () => setState(() => currentIndex = 3),
                    ),
                  ),

                  /// PROFILE
                  Expanded(
                    child: _NavItem(
                      icon: Icons.person,
                      label: 'Profile',
                      active: currentIndex == 4,
                      onTap: () => setState(() => currentIndex = 4),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;
    final scheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        width: double.infinity,
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
        decoration: BoxDecoration(
          color: active ? tokens.chipBackground : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 22,
              color: active ? scheme.primary : tokens.textSecondary,
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: active ? scheme.primary : tokens.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
