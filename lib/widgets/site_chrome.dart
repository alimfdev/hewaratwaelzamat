import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/blog_models.dart';
import '../theme/appearance.dart';
import '../theme/app_theme.dart';

const String kSiteLogoUrl =
    'https://7ewaratwelzamat.com/wp-content/uploads/2024/05/logo.png';
const String kHeaderBgUrl =
    'https://7ewaratwelzamat.com/wp-content/uploads/2024/08/bg.jpg';
const String kMinbarAiUrl = 'https://minbaralhwzah.carrd.co/';
const String kYoutubeUrl = 'https://www.youtube.com/@menbar_zedan';
const String kTiktokUrl = 'https://www.tiktok.com/@abo_abd_errahman';
const String kFacebookUrl =
    'https://facebook.com/p/%D9%82%D9%86%D8%A7%D8%A9-%D8%AD%D9%88%D8%A7%D8%B1%D8%A7%D8%AA-%D9%88%D8%A7%D9%84%D8%B2%D8%A7%D9%85%D8%A7%D8%AA-%D9%85%D9%86%D8%A8%D8%B1-%D9%88%D8%B2%D9%8A%D8%AF%D8%A7%D9%86-%D8%A7%D9%84%D8%B1%D8%B3%D9%85%D9%8A%D8%A9-61568099744227';
const String kWebsiteUrl = 'https://7ewaratwelzamat.com/';

const String kTelegramUsername = '@zedanu';
const String kTelegramUrl = 'https://t.me/zedanu';
const String kContactPhoneDisplay = '+20 10 02873648';
const String kContactPhoneNumber = '201002873648';
const String kWhatsappUrl = 'https://wa.me/201002873648';
const String kViberUrl = 'viber://chat?number=%2B201002873648';
Future<void> launchExternalUrl(BuildContext context, String url) async {
  final uri = Uri.tryParse(url);
  if (uri == null) return;
  try {
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('تعذر فتح الرابط: $url')));
    }
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('تعذر فتح الرابط: $url')));
    }
  }
}

// Deep maroon calligraphic header with emblem logo and promotional banner.
class SiteMaroonHeader extends StatelessWidget {
  const SiteMaroonHeader({super.key, required this.onLogoTap});

  final VoidCallback onLogoTap;

  @override
  Widget build(BuildContext context) {
    final isCompact = MediaQuery.sizeOf(context).width < 680;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppPalette.of(context).maroonHeader,
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            AppPalette.of(context).headerGradStart,
            AppPalette.of(context).maroonHeader,
            AppPalette.of(context).headerGradEnd,
          ],
        ),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: isCompact ? 14 : 24,
        vertical: isCompact ? 12 : 18,
      ),
      child: isCompact
          ? Column(
              children: [
                _PromoChannelBanner(isCompact: true),
                const SizedBox(height: 10),
                InkWell(
                  onTap: onLogoTap,
                  child: const _SiteBrandEmblem(compact: true),
                ),
              ],
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                InkWell(
                  onTap: onLogoTap,
                  child: const _SiteBrandEmblem(compact: false),
                ),
                const SizedBox(width: 24),
                const Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: _PromoChannelBanner(isCompact: false),
                  ),
                ),
              ],
            ),
    );
  }
}

class _SiteBrandEmblem extends StatelessWidget {
  const _SiteBrandEmblem({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.network(
          kSiteLogoUrl,
          height: compact ? 54 : 112,
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) => Container(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 12 : 18,
              vertical: compact ? 6 : 12,
            ),
            decoration: BoxDecoration(
              border: Border.all(
                color: AppPalette.of(context).goldAccent,
                width: 1.5,
              ),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'حوارات وإلزامات',
                  style: AppTheme.headingStyle(
                    AppPalette.of(context),
                    fontSize: compact ? 18 : 24,
                    color: AppPalette.of(context).goldAccent,
                  ),
                ),
                if (!compact)
                  Text(
                    'موقع حوارات وإلزامات',
                    style: AppTheme.metaStyle(
                      AppPalette.of(context),
                      fontSize: 11,
                      color: AppPalette.of(context).footerText,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _PromoChannelBanner extends StatelessWidget {
  const _PromoChannelBanner({required this.isCompact});

  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => launchExternalUrl(context, kYoutubeUrl),
      child: Container(
        constraints: BoxConstraints(
          maxWidth: isCompact ? double.infinity : 540,
        ),
        padding: EdgeInsets.symmetric(
          horizontal: isCompact ? 16 : 32,
          vertical: isCompact ? 8 : 14,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppPalette.of(context).promoBannerStart,
              AppPalette.of(context).promoAmberBg,
              AppPalette.of(context).promoBannerEnd,
            ],
          ),
          border: Border.all(
            color: AppPalette.of(context).goldAccent.withValues(alpha: 0.45),
          ),
        ),
        child: Center(
          child: Text(
            'على قناة منبر وزيدان  •  ترقبوا المناظرات',
            textAlign: TextAlign.center,
            style: AppTheme.headingStyle(
              AppPalette.of(context),
              fontSize: isCompact ? 14 : 18,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

/// Sticky brown navigation bar (#5A4130) matching the site's primary menu.
class SiteNavBar extends StatelessWidget {
  const SiteNavBar({
    super.key,
    required this.categories,
    required this.activeCategoryId,
    required this.onHomeTap,
    required this.onAboutTap,
    required this.onContactTap,
    required this.onCategoryTap,
    required this.onSearchTap,
    required this.onFavoritesTap,
    required this.onDrawerTap,
  });

  final List<BlogCategory> categories;
  final int? activeCategoryId;
  final VoidCallback onHomeTap;
  final VoidCallback onAboutTap;
  final VoidCallback onContactTap;
  final ValueChanged<BlogCategory> onCategoryTap;
  final VoidCallback onSearchTap;
  final VoidCallback onFavoritesTap;
  final VoidCallback onDrawerTap;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isMobile = width < 700;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppPalette.of(context).navBrown,
        border: Border(
          top: BorderSide(color: AppPalette.of(context).navBrown, width: 1),
          bottom: BorderSide(color: AppPalette.of(context).navBorder, width: 2),
        ),
      ),
      child: SizedBox(
        height: 54,
        child: Row(
          children: [
            IconButton(
              tooltip: 'القائمة',
              onPressed: onDrawerTap,
              icon: const Icon(Icons.menu, color: Colors.white),
            ),
            if (isMobile)
              Expanded(
                child: InkWell(
                  onTap: onHomeTap,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.network(
                        kSiteLogoUrl,
                        height: 36,
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) => const SizedBox.shrink(),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'منبر وزيدان',
                          style: AppTheme.headingStyle(
                            AppPalette.of(context),
                            fontSize: 16,
                            color: Colors.white,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _NavMenuItem(
                        label: 'الرئيسية',
                        isActive: activeCategoryId == null,
                        onTap: onHomeTap,
                      ),
                      _NavMenuItem(
                        label: 'عن الموقع',
                        isActive: false,
                        onTap: onAboutTap,
                      ),
                      for (final cat in categories.take(8))
                        _NavMenuItem(
                          label: cat.name,
                          isActive: activeCategoryId == cat.id,
                          onTap: () => onCategoryTap(cat),
                        ),
                      _NavMenuItem(
                        label: 'اتصل بنا',
                        isActive: false,
                        onTap: onContactTap,
                      ),
                    ],
                  ),
                ),
              ),
            IconButton(
              tooltip: 'المفضلة',
              onPressed: onFavoritesTap,
              icon: const Icon(
                Icons.bookmark_outline_rounded,
                color: Colors.white,
              ),
            ),
            IconButton(
              tooltip: 'بحث',
              onPressed: onSearchTap,
              icon: const Icon(Icons.search, color: Colors.white),
            ),
            const AppearanceToggleButton(),
            // _NavSocialIcon(
            //   tooltip: 'قناة يوتيوب',
            //   icon: Icons.play_circle_fill_rounded,
            //   color: const Color(0xFFFFFFFF),
            //   url: kYoutubeUrl,
            // ),
            // _NavSocialIcon(
            //   tooltip: 'تيك توك',
            //   icon: Icons.tiktok,
            //   color: const Color(0xFFFFFFFF),
            //   url: kTiktokUrl,
            // ),
          ],
        ),
      ),
    );
  }
}

/// Sun/moon button in the navigation bar that flips light and dark appearance.
class AppearanceToggleButton extends StatelessWidget {
  const AppearanceToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = AppearanceScope.maybeOf(context);
    if (scope == null) return const SizedBox.shrink();
    final isDark = scope.isDark;
    return IconButton(
      tooltip: isDark ? 'التبديل إلى الوضع الفاتح' : 'التبديل إلى الوضع الداكن',
      onPressed: () =>
          scope.onChanged(isDark ? AppearanceMode.light : AppearanceMode.dark),
      icon: Icon(
        isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
        color: Colors.white,
      ),
    );
  }
}

class _NavMenuItem extends StatelessWidget {
  const _NavMenuItem({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 54,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        color: isActive
            ? AppPalette.of(context).primaryBrown
            : Colors.transparent,
        alignment: Alignment.center,
        child: Text(
          label,
          style: AppTheme.headingStyle(
            AppPalette.of(context),
            fontSize: 13.5,
            fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

/// Modern off-canvas RTL navigation drawer.
/// Navigation items appear at the top; a compact brand strip sits at the bottom.
class SiteDrawer extends StatelessWidget {
  const SiteDrawer({
    super.key,
    required this.categories,
    required this.onHomeTap,
    required this.onCategoryTap,
    required this.onSearchTap,
    required this.onFavoritesTap,
    required this.onAboutTap,
    required this.onContactTap,
  });

  final List<BlogCategory> categories;
  final VoidCallback onHomeTap;
  final ValueChanged<BlogCategory> onCategoryTap;
  final VoidCallback onSearchTap;
  final VoidCallback onFavoritesTap;
  final VoidCallback onAboutTap;
  final VoidCallback onContactTap;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppPalette.of(context).surfaceIvory,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Drawer header: logo + site name + close button ─────────────
            Container(
              decoration: BoxDecoration(
                color: AppPalette.of(context).maroonHeader,
                gradient: LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: [
                    AppPalette.of(context).headerGradStart,
                    AppPalette.of(context).maroonHeader,
                    AppPalette.of(context).headerGradEnd,
                  ],
                ),
                border: Border(
                  bottom: BorderSide(
                    color: AppPalette.of(context).goldAccent,
                    width: 1.5,
                  ),
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // IconButton(
                        //   icon: const Icon(Icons.close),
                        //   color: Colors.white,
                        //   tooltip: 'إغلاق',
                        //   onPressed: () => Navigator.pop(context),
                        // ),
                        Image.network(
                          kSiteLogoUrl,
                          height: 42,
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) => Icon(
                            Icons.menu_book,
                            color: AppPalette.of(context).goldAccent,
                            size: 32,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'حوارات وإلزامات',
                                style: AppTheme.headingStyle(
                                  AppPalette.of(context),
                                  fontSize: 16,
                                  color: Colors.white,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'أبحاث - وثائق - حوارات',
                                style: AppTheme.metaStyle(
                                  AppPalette.of(context),
                                  fontSize: 11,
                                  color: AppPalette.of(context).goldAccent,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    color: Colors.white,
                    tooltip: 'إغلاق',
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            // ── Navigation items ────────────────────────────────────────────
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(top: 8),
                children: [
                  _DrawerNavTile(
                    icon: Icons.home_rounded,
                    label: 'الرئيسية',
                    onTap: () {
                      Navigator.pop(context);
                      onHomeTap();
                    },
                  ),
                  _DrawerNavTile(
                    icon: Icons.search_rounded,
                    label: 'البحث في المقالات',
                    onTap: () {
                      Navigator.pop(context);
                      onSearchTap();
                    },
                  ),
                  _DrawerNavTile(
                    icon: Icons.bookmark_rounded,
                    label: 'المقالات المفضلة',
                    onTap: () {
                      Navigator.pop(context);
                      onFavoritesTap();
                    },
                  ),
                  if (categories.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 6),
                      child: Text(
                        'أقسام الموقع',
                        style: AppTheme.metaStyle(
                          AppPalette.of(context),
                          fontSize: 11,
                          color: AppPalette.of(context).textMeta,
                        ),
                      ),
                    ),
                    for (final cat in categories)
                      _DrawerCategoryTile(
                        category: cat,
                        onTap: () {
                          Navigator.pop(context);
                          onCategoryTap(cat);
                        },
                      ),
                  ],
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Divider(height: 1),
                  ),
                  _DrawerNavTile(
                    icon: Icons.info_outline_rounded,
                    label: 'عن الموقع',
                    onTap: () {
                      Navigator.pop(context);
                      onAboutTap();
                    },
                  ),
                  _DrawerNavTile(
                    icon: Icons.mail_outline_rounded,
                    label: 'اتصل بنا',
                    onTap: () {
                      Navigator.pop(context);
                      onContactTap();
                    },
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Divider(height: 1),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 6),
                    child: Text(
                      'التواصل المباشر',
                      style: AppTheme.metaStyle(
                        AppPalette.of(context),
                        fontSize: 11,
                        color: AppPalette.of(context).textMeta,
                      ),
                    ),
                  ),
                  _DrawerNavTile(
                    icon: FontAwesomeIcons.telegram,
                    label: 'تلغرام ($kTelegramUsername)',
                    onTap: () {
                      Navigator.pop(context);
                      launchExternalUrl(context, kTelegramUrl);
                    },
                  ),
                  _DrawerNavTile(
                    icon: FontAwesomeIcons.whatsapp,
                    label: 'واتساب ($kContactPhoneDisplay)',
                    onTap: () {
                      Navigator.pop(context);
                      launchExternalUrl(context, kWhatsappUrl);
                    },
                  ),
                  // _DrawerNavTile(
                  //   icon: FontAwesomeIcons.viber,
                  //   label: 'فايبـر ($kContactPhoneDisplay)',
                  //   onTap: () {
                  //     Navigator.pop(context);
                  //     launchExternalUrl(context, kViberUrl);
                  //   },
                  // ),
                  if (AppearanceScope.maybeOf(context) != null) ...[
                    const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: Divider(height: 1),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 6),
                      child: Text(
                        'مظهر التطبيق',
                        style: AppTheme.metaStyle(
                          AppPalette.of(context),
                          fontSize: 11,
                        ),
                      ),
                    ),
                    const _DrawerAppearanceTiles(),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Three-way appearance choice shown inside the drawer.
class _DrawerAppearanceTiles extends StatelessWidget {
  const _DrawerAppearanceTiles();

  @override
  Widget build(BuildContext context) {
    final scope = AppearanceScope.maybeOf(context);
    if (scope == null) return const SizedBox.shrink();
    const options = [
      (
        AppearanceMode.system,
        'حسب إعداد الجهاز',
        Icons.brightness_auto_outlined,
      ),
      (AppearanceMode.light, 'فاتح', Icons.light_mode_outlined),
      (AppearanceMode.dark, 'داكن', Icons.dark_mode_outlined),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (mode, label, icon) in options)
          ListTile(
            dense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 20),
            leading: Icon(
              scope.mode == mode
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: AppPalette.of(context).accent,
              size: 20,
            ),
            title: Text(
              label,
              style: AppTheme.bodyStyle(
                AppPalette.of(context),
                fontSize: 14,
                fontWeight: scope.mode == mode
                    ? FontWeight.w700
                    : FontWeight.w500,
              ),
            ),
            trailing: Icon(
              icon,
              size: 18,
              color: AppPalette.of(context).textMeta,
            ),
            onTap: () => scope.onChanged(mode),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
      ],
    );
  }
}

class _DrawerNavTile extends StatelessWidget {
  const _DrawerNavTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final Object icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Widget iconWidget = icon is FaIconData
        ? FaIcon(
            icon as FaIconData,
            color: AppPalette.of(context).accent,
            size: 20,
          )
        : Icon(
            icon as IconData,
            color: AppPalette.of(context).accent,
            size: 22,
          );

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
      leading: iconWidget,
      title: Text(
        label,
        style: AppTheme.bodyStyle(AppPalette.of(context), fontSize: 15),
      ),
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    );
  }
}

class _DrawerCategoryTile extends StatelessWidget {
  const _DrawerCategoryTile({required this.category, required this.onTap});

  final BlogCategory category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
      leading: Icon(
        Icons.chevron_left_rounded,
        size: 20,
        color: AppPalette.of(context).accent,
      ),
      title: Text(
        category.name,
        style: AppTheme.bodyStyle(
          AppPalette.of(context),
          fontSize: 14,
          height: 1.4,
        ),
      ),
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: AppPalette.of(context).primaryBrown.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          '${category.count}',
          style: AppTheme.metaStyle(
            AppPalette.of(context),
            fontSize: 11,
            color: AppPalette.of(context).accent,
          ),
        ),
      ),
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    );
  }
}

/// Pre-content horizontal promotional banner for "منبر الحوزة".
// class MinbarPromoBanner extends StatelessWidget {
//   const MinbarPromoBanner({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return InkWell(
//       onTap: () => launchExternalUrl(context, kMinbarAiUrl),
//       child: Container(
//         width: double.infinity,
//         margin: const EdgeInsets.symmetric(vertical: 14),
//         padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             colors: [
//               AppPalette.of(context).promoCardStart,
//               AppPalette.of(context).promoCardMid,
//               AppPalette.of(context).promoCardEnd,
//             ],
//           ),
//           border: Border.all(color: AppPalette.of(context).borderLight),
//           borderRadius: BorderRadius.circular(2),
//         ),
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Container(
//               width: 38,
//               height: 38,
//               decoration: BoxDecoration(
//                 color: const Color(0xFF1D4E78),
//                 borderRadius: BorderRadius.circular(8),
//               ),
//               child: const Icon(
//                 Icons.smart_toy_outlined,
//                 color: Colors.white,
//                 size: 22,
//               ),
//             ),
//             const SizedBox(width: 12),
//             Flexible(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     'منبر الحوزة للرد على الشيعة الإثناعشرية',
//                     style: AppTheme.headingStyle(
//                       AppPalette.of(context),
//                       fontSize: 14,
//                       color: AppPalette.of(context).textPrimary,
//                       height: 1.3,
//                     ),
//                   ),
//                   const SizedBox(height: 2),
//                   Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       Flexible(
//                         child: Text(
//                           'محاور سني بالذكاء الاصطناعي',
//                           style: AppTheme.metaStyle(
//                             AppPalette.of(context),
//                             fontSize: 12.5,
//                             color: AppPalette.of(context).amberText,
//                           ),
//                         ),
//                       ),
//                       const SizedBox(width: 8),
//                       Text(
//                         'اضغط هنا',
//                         style: AppTheme.headingStyle(
//                           AppPalette.of(context),
//                           fontSize: 12.5,
//                           color: AppPalette.of(context).headingRed,
//                           height: 1.2,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

/// Full-width #755743 section title bar with optional "عرض الكل" action.
class SectionHeaderBar extends StatelessWidget {
  const SectionHeaderBar({super.key, required this.title, this.onViewAll});

  final String title;
  final VoidCallback? onViewAll;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppPalette.of(context).primaryBrown,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              title,
              style: AppTheme.headingStyle(
                AppPalette.of(context),
                fontSize: 15,
                color: Colors.white,
                height: 1.3,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (onViewAll != null)
            InkWell(
              onTap: onViewAll,
              child: Text(
                'عرض الكل',
                style: AppTheme.metaStyle(
                  AppPalette.of(context),
                  fontSize: 12,
                  color: Colors.white.withValues(alpha: 0.9),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Sleek, compact social links footer shared across all screens.
class SiteFooter extends StatelessWidget {
  const SiteFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
      decoration: BoxDecoration(
        color: palette.isDark
            ? const Color(0xFF14100C)
            : const Color(0xFF28211C),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: Column(
            children: [
              Text(
                'تابعنا على المنصات الرسمية',
                style: AppTheme.metaStyle(
                  palette,
                  fontSize: 12,
                  color: palette.footerText,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 10,
                runSpacing: 10,
                children: [
                  _SocialChipButton(
                    label: 'يوتيوب',
                    icon: FontAwesomeIcons.youtube,
                    color: palette.youtubeRed,
                    onTap: () => launchExternalUrl(context, kYoutubeUrl),
                  ),
                  _SocialChipButton(
                    label: 'تيك توك',
                    icon: FontAwesomeIcons.tiktok,
                    color: const Color(0xFF111111),
                    borderColor: Colors.white.withValues(alpha: 0.16),
                    onTap: () => launchExternalUrl(context, kTiktokUrl),
                  ),
                  _SocialChipButton(
                    label: 'فيسبوك',
                    icon: FontAwesomeIcons.facebook,
                    color: palette.facebookBlue,
                    onTap: () => launchExternalUrl(context, kFacebookUrl),
                  ),
                  _SocialChipButton(
                    label: 'تلغرام',
                    icon: FontAwesomeIcons.telegram,
                    color: const Color(0xFF0088CC),
                    onTap: () => launchExternalUrl(context, kTelegramUrl),
                  ),
                  _SocialChipButton(
                    label: 'واتساب',
                    icon: FontAwesomeIcons.whatsapp,
                    color: const Color(0xFF25D366),
                    onTap: () => launchExternalUrl(context, kWhatsappUrl),
                  ),
                  // _SocialChipButton(
                  //   label: 'فايبـر',
                  //   icon: FontAwesomeIcons.viber,
                  //   color: const Color(0xFF7360F2),
                  //   onTap: () => launchExternalUrl(context, kViberUrl),
                  // ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                '© ${DateTime.now().year} - موقع حوارات وإلزامات',
                textAlign: TextAlign.center,
                style: AppTheme.metaStyle(
                  palette,
                  fontSize: 11.5,
                  color: palette.footerText.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SocialChipButton extends StatelessWidget {
  const _SocialChipButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
    this.borderColor,
  });

  final String label;
  final Object icon;
  final Color color;
  final Color? borderColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Widget iconWidget = icon is FaIconData
        ? FaIcon(icon as FaIconData, color: Colors.white, size: 16)
        : Icon(icon as IconData, color: Colors.white, size: 18);

    return Material(
      color: color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: borderColor != null
            ? BorderSide(color: borderColor!)
            : BorderSide.none,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              iconWidget,
              const SizedBox(width: 6),
              Text(
                label,
                style: AppTheme.headingStyle(
                  AppPalette.of(context),
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  height: 1.15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
