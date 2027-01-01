import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'site_chrome.dart';

/// Floating bottom dock placing all primary navigation, search, favorites,
/// theme toggle, and back actions within easy thumb reach.
class FloatingBottomDock extends StatelessWidget {
  const FloatingBottomDock({
    super.key,
    required this.onMenuTap,
    this.onHomeTap,
    this.onSearchTap,
    this.onFavoritesTap,
    this.onBackTap,
    this.onScrollToTop,
    this.canPop = false,
    this.showBackToTop = false,
  });

  final VoidCallback onMenuTap;
  final VoidCallback? onHomeTap;
  final VoidCallback? onSearchTap;
  final VoidCallback? onFavoritesTap;
  final VoidCallback? onBackTap;
  final VoidCallback? onScrollToTop;
  final bool canPop;
  final bool showBackToTop;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8, left: 12, right: 12),
        child: Center(
          heightFactor: 1.0,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Container(
              height: 56,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: palette.isDark
                    ? const Color(0xFF280B0D)
                    : palette.navBrown,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: palette.goldAccent.withValues(alpha: 0.55),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(
                      alpha: palette.isDark ? 0.45 : 0.25,
                    ),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // 1. Menu / Sidebar Toggle Button (Always on Right in RTL)
                  _DockIconButton(
                    tooltip: 'القائمة',
                    icon: Icons.menu_rounded,
                    onPressed: onMenuTap,
                  ),

                  // 2. Home Button
                  if (onHomeTap != null)
                    _DockIconButton(
                      tooltip: 'الرئيسية',
                      icon: Icons.home_rounded,
                      onPressed: onHomeTap!,
                    ),

                  // 3. Search Button
                  if (onSearchTap != null)
                    _DockIconButton(
                      tooltip: 'بحث',
                      icon: Icons.search_rounded,
                      onPressed: onSearchTap!,
                    ),

                  // 4. Favorites Button
                  if (onFavoritesTap != null)
                    _DockIconButton(
                      tooltip: 'المفضلة',
                      icon: Icons.bookmark_outline_rounded,
                      onPressed: onFavoritesTap!,
                    ),

                  // 5. Theme Toggle Button
                  const AppearanceToggleButton(),

                  // 6. Scroll To Top FAB Button (if scrolled down)
                  if (showBackToTop && onScrollToTop != null)
                    _DockIconButton(
                      tooltip: 'أعلى الصفحة',
                      icon: Icons.keyboard_arrow_up_rounded,
                      onPressed: onScrollToTop!,
                      highlight: true,
                    ),

                  // 7. Back Button (if on a detail/sub screen)
                  if (canPop && onBackTap != null)
                    _DockIconButton(
                      tooltip: 'رجوع',
                      icon: Icons.arrow_back_rounded,
                      onPressed: onBackTap!,
                      highlight: true,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DockIconButton extends StatelessWidget {
  const _DockIconButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
    this.highlight = false,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Tooltip(
      message: tooltip,
      child: Material(
        animationDuration: Duration.zero,
        color: highlight
            ? palette.goldAccent.withValues(alpha: 0.22)
            : Colors.transparent,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: IconButton(
          onPressed: onPressed,
          icon: Icon(
            icon,
            color: highlight ? palette.goldAccent : Colors.white,
            size: 22,
          ),
          constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
          padding: EdgeInsets.zero,
        ),
      ),
    );
  }
}
