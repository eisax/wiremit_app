import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:wm_ui/wm_ui.dart';
import '../../core/wm_page_route.dart';
import '../identity/verify_document_screen.dart';
import '../wallet/card_details_screen.dart';
import 'activity_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';

/// Root 4-tab navigation shell matching Screen 1 (Home, Cards, Activity, Profile).
class ShellScaffold extends StatefulWidget {
  const ShellScaffold({super.key});

  @override
  State<ShellScaffold> createState() => _ShellScaffoldState();
}

class _ShellScaffoldState extends State<ShellScaffold> {
  int _tabIndex = 0;

  void _openCardFlow() {
    Navigator.of(context).push(
      WmPageRoute<void>(
        builder: (_) => const CardDetailsScreen(),
      ),
    );
  }

  void _openIdentityFlow() {
    Navigator.of(context).push(
      WmPageRoute<void>(
        builder: (_) => const VerifyDocumentScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.wmColors;
    final motionDuration = WmMotion.durationOf(context);

    final Widget activePage = switch (_tabIndex) {
      0 => HomeScreen(
          key: const ValueKey('tab_home'),
          onOpenCard: _openCardFlow,
          onStartIdentity: _openIdentityFlow,
          onSeeAllActivity: () => setState(() => _tabIndex = 2),
        ),
      1 => const CardDetailsScreen(
          key: ValueKey('tab_cards'),
          showBackButton: false,
        ),
      2 => const ActivityScreen(key: ValueKey('tab_activity')),
      _ => const ProfileScreen(key: ValueKey('tab_profile')),
    };

    return Scaffold(
      body: AnimatedSwitcher(
        duration: motionDuration,
        switchInCurve: WmMotion.curve,
        switchOutCurve: Curves.easeIn,
        transitionBuilder: (child, animation) {
          if (motionDuration == Duration.zero) return child;
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.015),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          );
        },
        child: activePage,
      ),
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          indicatorColor: Colors.transparent,
          overlayColor: WidgetStateProperty.all(Colors.transparent),
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            final isSelected = states.contains(WidgetState.selected);
            return WmTypography.caption.copyWith(
              color: isSelected ? colors.primary : colors.textSecondary,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              fontSize: 12,
            );
          }),
        ),
        child: NavigationBar(
          selectedIndex: _tabIndex,
          backgroundColor: colors.surface,
          indicatorColor: Colors.transparent,
          onDestinationSelected: (index) => setState(() => _tabIndex = index),
          destinations: [
            NavigationDestination(
              icon: _NavSvgIcon(
                asset: 'assets/icons/home-outline.svg',
                color: colors.textSecondary,
              ),
              selectedIcon: _NavSvgIcon(
                asset: 'assets/icons/home-solid.svg',
                color: colors.primary,
              ),
              label: 'Home',
            ),
            NavigationDestination(
              icon: _NavSvgIcon(
                asset: 'assets/icons/cards_outline.svg',
                color: colors.textSecondary,
              ),
              selectedIcon: _NavSvgIcon(
                asset: 'assets/icons/cards_solid.svg',
                color: colors.primary,
              ),
              label: 'Cards',
            ),
            NavigationDestination(
              icon: _NavSvgIcon(
                asset: 'assets/icons/activity_outline.svg',
                color: colors.textSecondary,
              ),
              selectedIcon: _NavSvgIcon(
                asset: 'assets/icons/activity_solid.svg',
                color: colors.primary,
              ),
              label: 'Activity',
            ),
            NavigationDestination(
              icon: _NavSvgIcon(
                asset: 'assets/icons/profile_outline.svg',
                color: colors.textSecondary,
              ),
              selectedIcon: _NavSvgIcon(
                asset: 'assets/icons/profile_solid.svg',
                color: colors.primary,
              ),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

class _NavSvgIcon extends StatelessWidget {
  const _NavSvgIcon({
    required this.asset,
    required this.color,
  });

  final String asset;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: WmSpacing.iconSize,
      height: WmSpacing.iconSize,
      child: Center(
        child: SvgPicture.asset(
          asset,
          width: 20,
          height: 20,
          colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
        ),
      ),
    );
  }
}
