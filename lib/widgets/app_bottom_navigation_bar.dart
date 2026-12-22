import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../theme/appearance.dart';

/// Clean Material 3 Bottom Navigation Bar providing smooth one-handed access
/// to Home, Categories/Menu, Search, Favorites, Theme Toggle, and Back actions.
class AppBottomNavigationBar extends StatelessWidget {
  const AppBottomNavigationBar({
    super.key,
    required this.onMenuTap,
    this.onHomeTap,
    this.onSearchTap,
    this.onFavoritesTap,
    this.onBackTap,
    this.canPop = false,
    this.selectedIndex = 0,
  });

  final VoidCallback onMenuTap;
  final VoidCallback? onHomeTap;
  final VoidCallback? onSearchTap;
  final VoidCallback? onFavoritesTap;
  final VoidCallback? onBackTap;
  final bool canPop;
  final int selectedIndex;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final appearance = AppearanceScope.of(context);

    return Container(
      decoration: BoxDecoration(
        color: palette.navBrown,
        border: Border(
          top: BorderSide(
            color: palette.goldAccent.withValues(alpha: 0.35),
            width: 1.0,
          ),
        ),
      ),
      child: NavigationBarTheme(
        data: NavigationBarThemeData(
          height: 64,
          backgroundColor: palette.navBrown,
          indicatorColor: palette.goldAccent.withValues(alpha: 0.22),
          iconTheme: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return IconThemeData(color: palette.goldAccent, size: 22);
            }
            return const IconThemeData(color: Colors.white70, size: 22);
          }),
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            final isSelected = states.contains(WidgetState.selected);
            return TextStyle(
              fontFamily: 'Cairo',
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
              color: isSelected ? palette.goldAccent : Colors.white70,
            );
          }),
        ),
        child: NavigationBar(
          height: 56,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,
          selectedIndex: selectedIndex.clamp(0, 4),
          onDestinationSelected: (index) {
            switch (index) {
              case 0:
                if (onHomeTap != null) onHomeTap!();
                break;
              case 1:
                onMenuTap();
                break;
              case 2:
                if (onSearchTap != null) onSearchTap!();
                break;
              case 3:
                if (onFavoritesTap != null) onFavoritesTap!();
                break;
              case 4:
                if (canPop && onBackTap != null) {
                  onBackTap!();
                } else {
                  appearance.onChanged(
                    appearance.isDark
                        ? AppearanceMode.light
                        : AppearanceMode.dark,
                  );
                }
                break;
            }
          },
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: '',
            ),
            const NavigationDestination(
              icon: Icon(Icons.menu),
              selectedIcon: Icon(Icons.menu),
              label: '',
            ),
            const NavigationDestination(
              icon: Icon(Icons.search_rounded),
              selectedIcon: Icon(Icons.search_rounded),
              label: '',
            ),
            const NavigationDestination(
              icon: Icon(Icons.bookmark_outline_rounded),
              selectedIcon: Icon(Icons.bookmark_rounded),
              label: '',
            ),
            if (canPop)
              const NavigationDestination(
                icon: Icon(Icons.arrow_back_rounded),
                selectedIcon: Icon(Icons.arrow_back_rounded),
                label: '',
              )
            else
              NavigationDestination(
                icon: Icon(
                  appearance.isDark
                      ? Icons.light_mode_outlined
                      : Icons.dark_mode_outlined,
                ),
                selectedIcon: Icon(
                  appearance.isDark
                      ? Icons.light_mode_rounded
                      : Icons.dark_mode_rounded,
                ),
                label: '',
              ),
          ],
        ),
      ),
    );
  }
}
