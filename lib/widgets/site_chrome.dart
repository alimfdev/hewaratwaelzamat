import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/blog_models.dart';
import '../theme/app_theme.dart';

const String kSiteLogoUrl =
    'https://7ewaratwelzamat.com/wp-content/uploads/2024/05/logo.png';
const String kHeaderBgUrl =
    'https://7ewaratwelzamat.com/wp-content/uploads/2024/08/bg.jpg';
const String kMinbarAiUrl = 'https://minbaralhwzah.carrd.co/';
const String kYoutubeUrl = 'https://www.youtube.com/@menbar_zedan';
const String kTiktokUrl = 'https://www.tiktok.com/@abo_abd_errahman';
const String kFacebookUrl = 'https://www.facebook.com/';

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
      decoration: const BoxDecoration(
        color: AppColors.maroonHeader,
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            Color(0xFF4A0304),
            AppColors.maroonHeader,
            Color(0xFF2B0001),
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
              border: Border.all(color: AppColors.goldAccent, width: 1.5),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'حوارات وإلزامات',
                  style: AppTheme.headingStyle(
                    fontSize: compact ? 18 : 24,
                    color: AppColors.goldAccent,
                  ),
                ),
                if (!compact)
                  Text(
                    'موقع حوارات وإلزامات',
                    style: AppTheme.metaStyle(
                      fontSize: 11,
                      color: AppColors.footerText,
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
          gradient: const LinearGradient(
            colors: [
              Color(0xFF9E6100),
              AppColors.promoAmberBg,
              Color(0xFF6B3E00),
            ],
          ),
          border: Border.all(
            color: AppColors.goldAccent.withValues(alpha: 0.45),
          ),
        ),
        child: Center(
          child: Text(
            'على قناة منبر وزيدان  •  ترقبوا المناظرات',
            textAlign: TextAlign.center,
            style: AppTheme.headingStyle(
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
    required this.onDrawerTap,
  });

  final List<BlogCategory> categories;
  final int? activeCategoryId;
  final VoidCallback onHomeTap;
  final VoidCallback onAboutTap;
  final VoidCallback onContactTap;
  final ValueChanged<BlogCategory> onCategoryTap;
  final VoidCallback onSearchTap;
  final VoidCallback onDrawerTap;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isMobile = width < 700;

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.navBrown,
        border: Border(
          top: BorderSide(color: AppColors.navBrown, width: 1),
          bottom: BorderSide(color: AppColors.navBorder, width: 2),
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
                          ' حوارات وإلزامات منبر وزيدان',
                          style: AppTheme.headingStyle(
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
              tooltip: 'بحث',
              onPressed: onSearchTap,
              icon: const Icon(Icons.search, color: Colors.white),
            ),
            _NavSocialIcon(
              tooltip: 'قناة يوتيوب',
              icon: Icons.play_circle_fill_rounded,
              // icon: FontAwesomeIcons.youtube,
              color: const Color(0xFFFFFFFF),
              url: kYoutubeUrl,
            ),
            _NavSocialIcon(
              tooltip: 'تيك توك',
              icon: Icons.tiktok,
              color: const Color(0xFFFFFFFF),
              url: kTiktokUrl,
            ),
          ],
        ),
      ),
    );
  }
}

class _NavSocialIcon extends StatelessWidget {
  const _NavSocialIcon({
    required this.tooltip,
    required this.icon,
    required this.color,
    required this.url,
  });

  final String tooltip;
  final IconData icon;
  final Color color;
  final String url;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: () => launchExternalUrl(context, url),
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          child: Icon(icon, color: color, size: 20),
        ),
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
        color: isActive ? AppColors.primaryBrown : Colors.transparent,
        alignment: Alignment.center,
        child: Text(
          label,
          style: AppTheme.headingStyle(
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
    required this.onAboutTap,
    required this.onContactTap,
  });

  final List<BlogCategory> categories;
  final VoidCallback onHomeTap;
  final ValueChanged<BlogCategory> onCategoryTap;
  final VoidCallback onSearchTap;
  final VoidCallback onAboutTap;
  final VoidCallback onContactTap;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppColors.surfaceIvory,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Drawer header: logo + site name + close button ─────────────
            Container(
              decoration: const BoxDecoration(
                color: AppColors.maroonHeader,
                gradient: LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: [
                    Color(0xFF4A0304),
                    AppColors.maroonHeader,
                    Color(0xFF2B0001),
                  ],
                ),
                border: Border(
                  bottom: BorderSide(color: AppColors.goldAccent, width: 1.5),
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
                          errorBuilder: (_, _, _) => const Icon(
                            Icons.menu_book,
                            color: AppColors.goldAccent,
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
                                  fontSize: 16,
                                  color: Colors.white,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'أبحاث - وثائق - حوارات',
                                style: AppTheme.metaStyle(
                                  fontSize: 11,
                                  color: AppColors.goldAccent,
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
                  if (categories.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 6),
                      child: Text(
                        'أقسام الموقع',
                        style: AppTheme.metaStyle(
                          fontSize: 11,
                          color: AppColors.textMeta,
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
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerNavTile extends StatelessWidget {
  const _DrawerNavTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
      leading: Icon(icon, color: AppColors.primaryBrown, size: 22),
      title: Text(label, style: AppTheme.bodyStyle(fontSize: 15)),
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
      leading: const Icon(
        Icons.chevron_left_rounded,
        size: 20,
        color: AppColors.primaryBrown,
      ),
      title: Text(
        category.name,
        style: AppTheme.bodyStyle(fontSize: 14, height: 1.4),
      ),
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: AppColors.primaryBrown.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          '${category.count}',
          style: AppTheme.metaStyle(
            fontSize: 11,
            color: AppColors.primaryBrown,
          ),
        ),
      ),
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    );
  }
}

/// Pre-content horizontal promotional banner for "منبر الحوزة".
class MinbarPromoBanner extends StatelessWidget {
  const MinbarPromoBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => launchExternalUrl(context, kMinbarAiUrl),
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.symmetric(vertical: 14),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFF6F1E3), Color(0xFFFFFFFF), Color(0xFFF4ECDA)],
          ),
          border: Border.all(color: AppColors.borderLight),
          borderRadius: BorderRadius.circular(2),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: const Color(0xFF1D4E78),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.smart_toy_outlined,
                color: Colors.white,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'منبر الحوزة للرد على الشيعة الإثناعشرية',
                    style: AppTheme.headingStyle(
                      fontSize: 14,
                      color: AppColors.textPrimary,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          'محاور سني بالذكاء الاصطناعي',
                          style: AppTheme.metaStyle(
                            fontSize: 12.5,
                            color: AppColors.promoAmberBg,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'اضغط هنا',
                        style: AppTheme.headingStyle(
                          fontSize: 12.5,
                          color: AppColors.headingRed,
                          height: 1.2,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Full-width #755743 section title bar with optional "عرض الكل" action.
class SectionHeaderBar extends StatelessWidget {
  const SectionHeaderBar({super.key, required this.title, this.onViewAll});

  final String title;
  final VoidCallback? onViewAll;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.primaryBrown,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              title,
              style: AppTheme.headingStyle(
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

/// Footer social banner strip (#292929) + copyright bar (#28211C).
class SiteFooter extends StatelessWidget {
  const SiteFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final isCompact = MediaQuery.sizeOf(context).width < 600;
    return Column(
      children: [
        Container(
          width: double.infinity,
          color: AppColors.footerSocialBg,
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          child: Center(
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 0,
              runSpacing: 8,
              children: [
                _SocialBannerTile(
                  title: 'Youtube',
                  subtitle: 'تابعنا على اليوتيوب',
                  color: AppColors.youtubeRed,
                  icon: Icons.play_arrow,
                  width: isCompact ? 280 : 250,
                  onTap: () => launchExternalUrl(context, kYoutubeUrl),
                ),
                _SocialBannerTile(
                  title: 'TikTok',
                  subtitle: ' تابعنا على تيك توك',
                  color: AppColors.tiktok,
                  icon: Icons.tiktok,
                  width: isCompact ? 280 : 250,
                  onTap: () => launchExternalUrl(context, kTiktokUrl),
                ),
              ],
            ),
          ),
        ),
        Container(
          width: double.infinity,
          color: AppColors.footerCopyrightBg,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Text(
            '© ${DateTime.now().year} - موقع حوارات وإلزامات. All Rights Reserved.',
            textAlign: TextAlign.center,
            style: AppTheme.metaStyle(
              fontSize: 12,
              color: AppColors.footerText,
            ),
          ),
        ),
      ],
    );
  }
}

class _SocialBannerTile extends StatelessWidget {
  const _SocialBannerTile({
    required this.title,
    required this.subtitle,
    required this.color,
    required this.icon,
    required this.width,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final Color color;
  final IconData icon;
  final double width;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: width,
        color: color,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              width: 36,
              height: 36,
              color: Colors.black.withValues(alpha: 0.18),
              child: Icon(icon, color: Colors.white, size: 22),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  title,
                  style: AppTheme.headingStyle(
                    fontSize: 14,
                    color: Colors.white,
                    height: 1.2,
                  ),
                ),
                Text(
                  subtitle,
                  style: AppTheme.metaStyle(
                    fontSize: 11.5,
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
