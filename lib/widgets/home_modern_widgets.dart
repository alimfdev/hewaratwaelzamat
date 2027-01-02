import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../models/blog_models.dart';
import '../theme/app_theme.dart';
import '../utils/favorites_store.dart';
import '../utils/html_content_parser.dart';
import 'site_chrome.dart';

/// Shared smooth network image with gentle fade-in and placeholder fallback.
class SmoothPostImage extends StatelessWidget {
  const SmoothPostImage({
    super.key,
    required this.url,
    this.cacheWidth,
    this.fit = BoxFit.cover,
    this.placeholder,
    this.alignTop = false,
  });

  final String? url;
  final int? cacheWidth;
  final BoxFit fit;
  final Widget? placeholder;
  final bool alignTop;

  @override
  Widget build(BuildContext context) {
    final fallback = placeholder ?? _SoftImagePlaceholder(alignTop: alignTop);
    final trimmed = url?.trim() ?? '';
    if (trimmed.isEmpty) return fallback;

    return Image.network(
      trimmed,
      fit: fit,
      cacheWidth: cacheWidth ?? 720,
      filterQuality: FilterQuality.medium,
      gaplessPlayback: true,
      errorBuilder: (_, _, _) => fallback,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded) return child;
        if (kIsWeb) return frame == null ? fallback : child;
        return Stack(
          fit: StackFit.expand,
          children: [
            fallback,
            AnimatedOpacity(
              opacity: frame == null ? 0.0 : 1.0,
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOut,
              child: child,
            ),
          ],
        );
      },
    );
  }
}

class _SoftImagePlaceholder extends StatelessWidget {
  const _SoftImagePlaceholder({this.alignTop = false});

  final bool alignTop;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            palette.headerGradStart,
            palette.maroonHeader,
            palette.headerGradEnd,
          ],
        ),
      ),
      child: Align(
        alignment: alignTop ? const Alignment(0, -0.35) : Alignment.center,
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Image.network(
            kSiteLogoUrl,
            height: 54,
            cacheHeight: 120,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
            isAntiAlias: true,
            errorBuilder: (_, _, _) => Icon(
              Icons.auto_stories_rounded,
              color: palette.goldAccent,
              size: 42,
            ),
          ),
        ),
      ),
    );
  }
}

/// Modern bookmark pill toggle with smooth animated icon transition.
class _BookmarkCircleButton extends StatelessWidget {
  const _BookmarkCircleButton({
    required this.post,
    this.onDarkSurface = true,
    this.size = 34,
  });

  final BlogPost post;
  final bool onDarkSurface;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scope = FavoritesScope.of(context);
    final isFav = scope.isFavorite(post.id);
    final palette = AppPalette.of(context);

    final bg = onDarkSurface
        ? Colors.black.withValues(alpha: 0.42)
        : palette.surfaceIvory;
    final fg = isFav
        ? palette.goldAccent
        : (onDarkSurface ? Colors.white : palette.textMeta);

    return Material(
      animationDuration: Duration.zero,
      color: bg,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => scope.toggleFavorite(post, context),
        child: SizedBox(
          width: size,
          height: size,
          child: Center(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              transitionBuilder: (child, anim) =>
                  ScaleTransition(scale: anim, child: child),
              child: Icon(
                isFav ? Icons.bookmark_rounded : Icons.bookmark_outline_rounded,
                key: ValueKey(isFav),
                color: fg,
                size: size * 0.52,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Soft card decoration that feels native in both light and dark modes.
BoxDecoration modernCardDecoration(
  AppPalette palette, {
  double radius = 16,
  bool elevated = true,
}) {
  return BoxDecoration(
    color: palette.cardWhite,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(
      color: palette.isDark
          ? palette.borderLight.withValues(alpha: 0.9)
          : palette.borderLight.withValues(alpha: 0.65),
      width: 1,
    ),
    boxShadow: elevated && !palette.isDark && !kIsWeb
        ? [
            BoxShadow(
              color: palette.maroonHeader.withValues(alpha: 0.055),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ]
        : null,
  );
}

/// Smooth section header with vertical accent bar and sleek "عرض الكل" button.
class HomeSectionHeader extends StatelessWidget {
  const HomeSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.onViewAll,
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onViewAll;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 4,
            height: subtitle != null ? 30 : 20,
            decoration: BoxDecoration(
              color: palette.goldAccent,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: AppTheme.headingStyle(
                    palette,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    height: 1.25,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: AppTheme.metaStyle(palette, fontSize: 12),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          if (onViewAll != null)
            Material(
              animationDuration: Duration.zero,
              color: palette.primaryBrown.withValues(
                alpha: palette.isDark ? 0.24 : 0.09,
              ),
              borderRadius: BorderRadius.circular(20),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onViewAll,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'عرض الكل',
                        style: AppTheme.headingStyle(
                          palette,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: palette.accent,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(width: 2),
                      Icon(
                        Icons.chevron_left_rounded,
                        size: 16,
                        color: palette.accent,
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Peeking, rounded, touch-first hero story carousel with animated pill indicators.
class HomeHeroCarousel extends StatefulWidget {
  const HomeHeroCarousel({
    super.key,
    required this.posts,
    required this.onPostTap,
  });

  final List<BlogPost> posts;
  final ValueChanged<BlogPost> onPostTap;

  @override
  State<HomeHeroCarousel> createState() => _HomeHeroCarouselState();
}

class _HomeHeroCarouselState extends State<HomeHeroCarousel> {
  PageController? _controller;
  double _lastViewportFraction = -1;
  int _currentIndex = 0;

  PageController _ensureController(double viewportFraction) {
    if (_controller == null || _lastViewportFraction != viewportFraction) {
      _controller?.dispose();
      _lastViewportFraction = viewportFraction;
      _controller = PageController(
        initialPage: _currentIndex.clamp(
          0,
          widget.posts.isEmpty ? 0 : widget.posts.length - 1,
        ),
        viewportFraction: viewportFraction,
      );
    }
    return _controller!;
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  void _goTo(int index) {
    final controller = _controller;
    if (controller == null || widget.posts.isEmpty) return;
    final target = (index + widget.posts.length) % widget.posts.length;
    controller.animateToPage(
      target,
      duration: const Duration(milliseconds: 340),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.posts.isEmpty) return const SizedBox.shrink();
    final palette = AppPalette.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final isCompact = width < 640;
    final isWide = width >= 880;
    final viewportFraction = widget.posts.length == 1
        ? 1.0
        : (isCompact ? 0.90 : 0.94);
    final slideHeight = isCompact ? 248.0 : (isWide ? 360.0 : 300.0);
    final controller = _ensureController(viewportFraction);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: slideHeight,
          child: Stack(
            children: [
              PageView.builder(
                controller: controller,
                itemCount: widget.posts.length,
                padEnds: true,
                onPageChanged: (index) => setState(() => _currentIndex = index),
                itemBuilder: (context, index) {
                  final post = widget.posts[index];
                  return AnimatedBuilder(
                    animation: controller,
                    builder: (context, child) {
                      double delta = 0;
                      if (controller.hasClients &&
                          controller.position.haveDimensions) {
                        delta =
                            (controller.page ?? _currentIndex.toDouble()) -
                            index;
                      } else {
                        delta = (_currentIndex - index).toDouble();
                      }
                      final scale = (1 - (delta.abs() * 0.045)).clamp(
                        0.93,
                        1.0,
                      );
                      return Transform.scale(scale: scale, child: child);
                    },
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: widget.posts.length == 1 ? 0 : 6,
                        vertical: 4,
                      ),
                      child: _HeroSlideCard(
                        post: post,
                        isCompact: isCompact,
                        onTap: () => widget.onPostTap(post),
                      ),
                    ),
                  );
                },
              ),
              if (isWide && widget.posts.length > 1) ...[
                Positioned(
                  right: 18,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: _FloatingCircleArrow(
                      icon: Icons.chevron_right_rounded,
                      onTap: () => _goTo(_currentIndex - 1),
                    ),
                  ),
                ),
                Positioned(
                  left: 18,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: _FloatingCircleArrow(
                      icon: Icons.chevron_left_rounded,
                      onTap: () => _goTo(_currentIndex + 1),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        if (widget.posts.length > 1) ...[
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(widget.posts.length, (i) {
              final active = i == _currentIndex;
              return GestureDetector(
                onTap: () => _goTo(i),
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 3,
                    vertical: 4,
                  ),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 240),
                    curve: Curves.easeOutCubic,
                    width: active ? 22 : 7,
                    height: 7,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: active
                          ? palette.accent
                          : palette.textMeta.withValues(alpha: 0.30),
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ],
    );
  }
}

class _HeroSlideCard extends StatelessWidget {
  const _HeroSlideCard({
    required this.post,
    required this.isCompact,
    required this.onTap,
  });

  final BlogPost post;
  final bool isCompact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return RepaintBoundary(
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: kIsWeb
              ? null
              : [
                  BoxShadow(
                    color: Colors.black.withValues(
                      alpha: palette.isDark ? 0.35 : 0.16,
                    ),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
        ),
        child: Material(
          animationDuration: Duration.zero,
          color: palette.maroonHeader,
          borderRadius: BorderRadius.circular(20),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Stack(
              fit: StackFit.expand,
              children: [
                const _SoftImagePlaceholder(alignTop: true),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: const [0.0, 0.42, 1.0],
                      colors: [
                        Colors.black.withValues(alpha: 0.12),
                        Colors.black.withValues(alpha: 0.25),
                        Colors.black.withValues(alpha: 0.86),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: palette.goldAccent.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      post.primaryCategoryName,
                      style: AppTheme.headingStyle(
                        palette,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF2B1606),
                        height: 1.15,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                Positioned(
                  top: 10,
                  left: 10,
                  child: _BookmarkCircleButton(post: post, onDarkSurface: true),
                ),
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 16,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        post.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.headingStyle(
                          palette,
                          fontSize: isCompact ? 17.5 : 23,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          height: 1.38,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            Icons.person_outline_rounded,
                            size: 14,
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              post.authorName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTheme.metaStyle(
                                palette,
                                fontSize: 11.5,
                                color: Colors.white.withValues(alpha: 0.9),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Icon(
                            Icons.schedule_rounded,
                            size: 13.5,
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            HtmlContentParser.formatArabicDate(post.date),
                            style: AppTheme.metaStyle(
                              palette,
                              fontSize: 11.5,
                              color: Colors.white.withValues(alpha: 0.9),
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
        ),
      ),
    );
  }
}

class _FloatingCircleArrow extends StatelessWidget {
  const _FloatingCircleArrow({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      animationDuration: Duration.zero,
      color: Colors.black.withValues(alpha: 0.42),
      shape: CircleBorder(
        side: BorderSide(color: Colors.white.withValues(alpha: 0.45)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 38,
          height: 38,
          child: Icon(icon, color: Colors.white, size: 24),
        ),
      ),
    );
  }
}

/// Horizontal pill chip strip for one-tap category exploration.
class HomeCategoryChipStrip extends StatelessWidget {
  const HomeCategoryChipStrip({
    super.key,
    required this.categories,
    required this.onCategoryTap,
  });

  final List<BlogCategory> categories;
  final ValueChanged<BlogCategory> onCategoryTap;

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty) return const SizedBox.shrink();
    final palette = AppPalette.of(context);

    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 2),
        itemCount: categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final cat = categories[index];
          return Material(
            animationDuration: Duration.zero,
            color: palette.cardWhite,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
              side: BorderSide(
                color: palette.borderLight.withValues(alpha: 0.9),
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => onCategoryTap(cat),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      cat.name,
                      style: AppTheme.headingStyle(
                        palette,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: palette.textPrimary,
                        height: 1.15,
                      ),
                    ),
                    if (cat.count > 0) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: palette.primaryBrown.withValues(
                            alpha: palette.isDark ? 0.30 : 0.10,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${cat.count}',
                          style: AppTheme.metaStyle(
                            palette,
                            fontSize: 10.5,
                            color: palette.accent,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Modern vertical story card with right-aligned Arabic typography.
class ModernStoryCard extends StatelessWidget {
  const ModernStoryCard({
    super.key,
    required this.post,
    required this.onTap,
    this.showExcerpt = true,
    this.imageHeight = 165,
  });

  final BlogPost post;
  final VoidCallback onTap;
  final bool showExcerpt;
  final double imageHeight;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return RepaintBoundary(
      child: Container(
        decoration: modernCardDecoration(palette, radius: 16),
        child: Material(
          animationDuration: Duration.zero,
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: imageHeight,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      SmoothPostImage(
                        url: post.featuredImageUrl,
                        cacheWidth: 720,
                      ),
                      Positioned(
                        top: 8,
                        left: 8,
                        child: _BookmarkCircleButton(post: post, size: 32),
                      ),
                      Positioned(
                        bottom: 10,
                        right: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: palette.primaryBrown.withValues(alpha: 0.92),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            post.primaryCategoryName,
                            style: AppTheme.metaStyle(
                              palette,
                              fontSize: 10.5,
                              color: Colors.white,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 13),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.headingStyle(
                          palette,
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          height: 1.42,
                        ),
                      ),
                      if (showExcerpt && post.excerpt.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          post.excerpt,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.bodyStyle(
                            palette,
                            fontSize: 12.8,
                            fontWeight: FontWeight.w400,
                            color: palette.textExcerpt,
                            height: 1.55,
                          ),
                        ),
                      ],
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              post.authorName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTheme.metaStyle(
                                palette,
                                fontSize: 11.5,
                                color: palette.accent,
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: Text(
                              '•',
                              style: TextStyle(color: palette.textMeta),
                            ),
                          ),
                          Text(
                            HtmlContentParser.formatArabicDate(post.date),
                            style: AppTheme.metaStyle(palette, fontSize: 11),
                          ),
                          const Spacer(),
                          if (post.commentCount > 0) ...[
                            Icon(
                              Icons.chat_bubble_outline_rounded,
                              size: 13,
                              color: palette.textMeta,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              '${post.commentCount}',
                              style: AppTheme.metaStyle(palette, fontSize: 11),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Compact horizontal story row for effortless mobile scanning.
class EditorialListCard extends StatelessWidget {
  const EditorialListCard({super.key, required this.post, required this.onTap});

  final BlogPost post;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return RepaintBoundary(
      child: Container(
        decoration: modernCardDecoration(palette, radius: 14, elevated: false),
        child: Material(
          animationDuration: Duration.zero,
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          post.primaryCategoryName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.metaStyle(
                            palette,
                            fontSize: 11,
                            color: palette.accent,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          post.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.headingStyle(
                            palette,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            height: 1.38,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              Icons.schedule_rounded,
                              size: 13,
                              color: palette.textMeta,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                HtmlContentParser.formatArabicDate(post.date),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTheme.metaStyle(
                                  palette,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            _BookmarkCircleButton(
                              post: post,
                              onDarkSurface: false,
                              size: 28,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      width: 102,
                      height: 92,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          SmoothPostImage(
                            url: post.featuredImageUrl,
                            cacheWidth: 320,
                          ),
                        ],
                      ),
                    ),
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

/// Tall modern overlay story card with rounded corners and soft gradient scrim.
class ModernOverlayCard extends StatelessWidget {
  const ModernOverlayCard({
    super.key,
    required this.post,
    required this.onTap,
    this.height = 250,
  });

  final BlogPost post;
  final VoidCallback onTap;
  final double height;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return RepaintBoundary(
      child: Container(
        height: height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          boxShadow: (palette.isDark || kIsWeb)
              ? null
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
        ),
        child: Material(
          animationDuration: Duration.zero,
          color: palette.overlayPhBottom,
          borderRadius: BorderRadius.circular(18),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Stack(
              fit: StackFit.expand,
              children: [
                SmoothPostImage(url: post.featuredImageUrl, cacheWidth: 640),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: const [0.0, 0.45, 1.0],
                      colors: [
                        Colors.black.withValues(alpha: 0.08),
                        Colors.black.withValues(alpha: 0.22),
                        Colors.black.withValues(alpha: 0.85),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.48),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.22),
                      ),
                    ),
                    child: Text(
                      post.primaryCategoryName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.metaStyle(
                        palette,
                        fontSize: 10.5,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 8,
                  left: 8,
                  child: _BookmarkCircleButton(post: post, size: 30),
                ),
                Positioned(
                  left: 14,
                  right: 14,
                  bottom: 14,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        post.title,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.headingStyle(
                          palette,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          height: 1.38,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        post.authorName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.metaStyle(
                          palette,
                          fontSize: 11,
                          color: Colors.white.withValues(alpha: 0.86),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One-shot smooth entrance animation for loaded home sections.
/// Pass a shared [progress] animation to drive multiple sections from a single
/// [AnimationController]. Once complete, removes the [Opacity] and [Transform]
/// layers so scrolling incurs zero extra compositing overhead.
class SmoothSectionReveal extends StatelessWidget {
  const SmoothSectionReveal({
    super.key,
    required this.child,
    this.delayMs = 0,
    this.progress,
  });

  final Widget child;
  final int delayMs;
  final Animation<double>? progress;

  static const int _revealDurationMs = 320;
  static const int _sharedTotalMs = 500;

  Widget _applyReveal(double t, Widget target) {
    if (t >= 0.999) return target;
    return Opacity(
      opacity: t,
      child: Transform.translate(
        offset: Offset(0, (1 - t) * 14),
        child: target,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final shared = progress;
    if (shared != null) {
      final begin = (delayMs / _sharedTotalMs).clamp(0.0, 0.65);
      final end = ((delayMs + _revealDurationMs) / _sharedTotalMs).clamp(
        begin + 0.1,
        1.0,
      );
      final curve = Interval(begin, end, curve: Curves.easeOutCubic);
      return AnimatedBuilder(
        animation: shared,
        builder: (context, child) {
          final value = curve.transform(shared.value);
          return _applyReveal(value, child!);
        },
        child: child,
      );
    }

    final totalMs = _revealDurationMs + delayMs;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: totalMs),
      curve: Interval(
        (delayMs / totalMs).clamp(0.0, 0.65),
        1.0,
        curve: Curves.easeOutCubic,
      ),
      builder: (context, value, child) => _applyReveal(value, child!),
      child: child,
    );
  }
}

/// Shimmering skeleton layout mirroring the modern home screen structure while loading.
/// Only rendered while loading so no ticker remains active once content loads.
class HomeLoadingSkeleton extends StatefulWidget {
  const HomeLoadingSkeleton({super.key});

  @override
  State<HomeLoadingSkeleton> createState() => _HomeLoadingSkeletonState();
}

class _HomeLoadingSkeletonState extends State<HomeLoadingSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final isCompact = MediaQuery.sizeOf(context).width < 640;

    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, _) {
        final t = Curves.easeInOut.transform(_pulseController.value);
        final baseColor = palette.isDark
            ? const Color(0xFF28211B)
            : const Color(0xFFEAE3D5);
        final highlightColor = palette.isDark
            ? const Color(0xFF382F27)
            : const Color(0xFFF5F0E6);
        final color = Color.lerp(baseColor, highlightColor, t) ?? baseColor;

        Widget box({
          double? width,
          required double height,
          double radius = 14,
        }) {
          return Container(
            width: width,
            height: height,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(radius),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 6),
            // Hero skeleton
            box(height: isCompact ? 242 : 340, radius: 20),
            const SizedBox(height: 16),
            // Indicator dots skeleton
            Center(child: box(width: 64, height: 7, radius: 8)),
            const SizedBox(height: 20),
            // Category chip strip skeleton
            Row(
              children: [
                box(width: 96, height: 36, radius: 20),
                const SizedBox(width: 8),
                box(width: 118, height: 36, radius: 20),
                const SizedBox(width: 8),
                box(width: 88, height: 36, radius: 20),
              ],
            ),
            const SizedBox(height: 26),
            // Section title skeleton
            Row(
              children: [
                box(width: 4, height: 22, radius: 4),
                const SizedBox(width: 10),
                box(width: 160, height: 18, radius: 8),
              ],
            ),
            const SizedBox(height: 14),
            // Featured card skeleton
            Container(
              padding: const EdgeInsets.only(bottom: 14),
              decoration: modernCardDecoration(palette, radius: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  box(height: 160, radius: 16),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        box(width: double.infinity, height: 16, radius: 6),
                        const SizedBox(height: 8),
                        box(width: 210, height: 16, radius: 6),
                        const SizedBox(height: 12),
                        box(width: 130, height: 12, radius: 6),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            // Compact list row skeletons
            for (var i = 0; i < 2; i++) ...[
              Container(
                padding: const EdgeInsets.all(10),
                decoration: modernCardDecoration(
                  palette,
                  radius: 14,
                  elevated: false,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          box(width: 72, height: 10, radius: 5),
                          const SizedBox(height: 8),
                          box(width: double.infinity, height: 14, radius: 6),
                          const SizedBox(height: 6),
                          box(width: 140, height: 14, radius: 6),
                          const SizedBox(height: 10),
                          box(width: 90, height: 10, radius: 5),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    box(width: 102, height: 92, radius: 12),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],
          ],
        );
      },
    );
  }
}

/// Responsive post collection: compact horizontal rows on phones,
/// rounded editorial card grid on tablets and desktop screens.
class ModernPostGrid extends StatelessWidget {
  const ModernPostGrid({
    super.key,
    required this.posts,
    required this.onPostTap,
    this.showExcerpt = true,
  });

  final List<BlogPost> posts;
  final ValueChanged<BlogPost> onPostTap;
  final bool showExcerpt;

  @override
  Widget build(BuildContext context) {
    if (posts.isEmpty) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 560) {
          return Column(
            children: [
              for (var i = 0; i < posts.length; i++) ...[
                EditorialListCard(
                  post: posts[i],
                  onTap: () => onPostTap(posts[i]),
                ),
                if (i < posts.length - 1) const SizedBox(height: 10),
              ],
            ],
          );
        }

        final cols = constraints.maxWidth >= 860 ? 3 : 2;
        const spacing = 14.0;
        final itemWidth = (constraints.maxWidth - spacing * (cols - 1)) / cols;
        return Wrap(
          spacing: spacing,
          runSpacing: 16,
          children: [
            for (final post in posts)
              SizedBox(
                width: itemWidth,
                child: ModernStoryCard(
                  post: post,
                  showExcerpt: showExcerpt,
                  imageHeight: 160,
                  onTap: () => onPostTap(post),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Pulsing skeleton for article listing screens (archive, search, etc.).
class ArticleListSkeleton extends StatefulWidget {
  const ArticleListSkeleton({super.key, this.itemCount = 5});

  final int itemCount;

  @override
  State<ArticleListSkeleton> createState() => _ArticleListSkeletonState();
}

class _ArticleListSkeletonState extends State<ArticleListSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, _) {
        final t = Curves.easeInOut.transform(_pulseController.value);
        final baseColor = palette.isDark
            ? const Color(0xFF28211B)
            : const Color(0xFFEAE3D5);
        final highlightColor = palette.isDark
            ? const Color(0xFF382F27)
            : const Color(0xFFF5F0E6);
        final color = Color.lerp(baseColor, highlightColor, t) ?? baseColor;

        Widget box({
          double? width,
          required double height,
          double radius = 12,
        }) {
          return Container(
            width: width,
            height: height,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(radius),
            ),
          );
        }

        return Column(
          children: [
            for (var i = 0; i < widget.itemCount; i++) ...[
              Container(
                padding: const EdgeInsets.all(10),
                decoration: modernCardDecoration(
                  palette,
                  radius: 14,
                  elevated: false,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          box(width: 72, height: 10, radius: 5),
                          const SizedBox(height: 8),
                          box(width: double.infinity, height: 14, radius: 6),
                          const SizedBox(height: 6),
                          box(width: 150, height: 14, radius: 6),
                          const SizedBox(height: 10),
                          box(width: 96, height: 10, radius: 5),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    box(width: 102, height: 92, radius: 12),
                  ],
                ),
              ),
              if (i < widget.itemCount - 1) const SizedBox(height: 10),
            ],
          ],
        );
      },
    );
  }
}

/// Optional micro-helper to keep section loading safe without leaks.
Future<T?> runSafely<T>(Future<T> future) async {
  try {
    return await future;
  } catch (_) {
    return null;
  }
}
