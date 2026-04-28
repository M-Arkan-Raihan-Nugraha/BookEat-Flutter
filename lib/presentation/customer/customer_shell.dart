import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:book_eat/l10n/app_localizations.dart';
import '../../core/constants/app_colors.dart';

class CustomerShell extends StatelessWidget {
  final Widget child;

  const CustomerShell({super.key, required this.child});

  int _getSelectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    if (location.startsWith('/home')) return 0;
    if (location.startsWith('/bookings')) return 1;
    if (location.startsWith('/profile')) return 2;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final selectedIndex = _getSelectedIndex(context);

    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border(
            top: BorderSide(
              color: AppColors.surfaceVariant,
              width: 0.5,
            ),
          ),
        ),
        child: NavigationBar(
          selectedIndex: selectedIndex,
          backgroundColor: AppColors.surface,
          indicatorColor: AppColors.primary.withValues(alpha: 0.15),
          surfaceTintColor: Colors.transparent,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          onDestinationSelected: (index) {
            switch (index) {
              case 0:
                context.go('/home');
                break;
              case 1:
                context.go('/bookings');
                break;
              case 2:
                context.go('/profile');
                break;
            }
          },
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.explore_outlined,
                  color: AppColors.onSurfaceMuted),
              selectedIcon:
                  const Icon(Icons.explore_rounded, color: AppColors.primary),
              label: l10n.home,
            ),
            NavigationDestination(
              icon: const Icon(Icons.calendar_today_outlined,
                  color: AppColors.onSurfaceMuted),
              selectedIcon: const Icon(Icons.calendar_today_rounded,
                  color: AppColors.primary),
              label: l10n.myBookings,
            ),
            NavigationDestination(
              icon: const Icon(Icons.person_outline,
                  color: AppColors.onSurfaceMuted),
              selectedIcon:
                  const Icon(Icons.person_rounded, color: AppColors.primary),
              label: l10n.profile,
            ),
          ],
        ),
      ),
    );
  }
}
