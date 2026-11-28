import 'package:material_ui/material_ui.dart';

import '../models/blog_models.dart';
import '../theme/app_theme.dart';
import '../utils/html_content_parser.dart';

/// Shared post thumbnail with placeholder fallback, video play badge, and #755743 category tag.
class PostThumbnail extends StatelessWidget {
  const PostThumbnail({
    super.key,
    required this.post,
    this.height = 175,
    this.showCategoryBadge = true,
  });

  final BlogPost post;
  final double height;
  final bool showCategoryBadge;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (post.featuredImageUrl != null &&
              post.featuredImageUrl!.isNotEmpty)
            Image.network(
              post.featuredImageUrl!,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const _ImagePlaceholder(),
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return const _ImagePlaceholder();
              },
            )
          else
            const _ImagePlaceholder(),
          if (post.isVideo)
            Positioned(
              top: 10,
              left: 10,
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.48),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 1.5),
                ),
                child: const Icon(
                  Icons.play_arrow,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          if (showCategoryBadge)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  color: AppColors.primaryBrown,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 3,
                  ),
                  child: Text(
                    post.primaryCategoryName,
                    style: AppTheme.metaStyle(
                      fontSize: 11,
                      color: Colors.white,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.placeholderBg,
      child: const Center(
        child: Icon(
          Icons.article_outlined,
          color: AppColors.textMeta,
          size: 34,
        ),
      ),
    );
  }
}

/// Full-width featured slider at the top of the homepage.
class HeroSlider extends StatefulWidget {
  const HeroSlider({super.key, required this.posts, required this.onPostTap});

  final List<BlogPost> posts;
  final ValueChanged<BlogPost> onPostTap;

  @override
  State<HeroSlider> createState() => _HeroSliderState();
}

class _HeroSliderState extends State<HeroSlider> {
  late final PageController _controller;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _controller = PageController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goTo(int index) {
    if (widget.posts.isEmpty) return;
    final target = (index + widget.posts.length) % widget.posts.length;
    _controller.animateToPage(
      target,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.posts.isEmpty) return const SizedBox.shrink();
    final isCompact = MediaQuery.sizeOf(context).width < 600;
    final slideHeight = isCompact ? 260.0 : 380.0;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        children: [
          SizedBox(
            height: slideHeight,
            child: Stack(
              children: [
                PageView.builder(
                  controller: _controller,
                  itemCount: widget.posts.length,
                  onPageChanged: (index) =>
                      setState(() => _currentIndex = index),
                  itemBuilder: (context, index) {
                    final post = widget.posts[index];
                    return InkWell(
                      onTap: () => widget.onPostTap(post),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          if (post.featuredImageUrl != null &&
                              post.featuredImageUrl!.isNotEmpty)
                            Image.network(
                              post.featuredImageUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) =>
                                  Container(color: const Color(0xFF8C9298)),
                            )
                          else
                            Container(
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Color(0xFFD5D9DE),
                                    Color(0xFF6B6F74),
                                  ],
                                ),
                              ),
                            ),
                          Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.black.withValues(alpha: 0.10),
                                  Colors.black.withValues(alpha: 0.72),
                                ],
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 44,
                              vertical: 24,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Container(
                                  color: AppColors.primaryBrown,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 3,
                                  ),
                                  child: Text(
                                    post.primaryCategoryName,
                                    style: AppTheme.metaStyle(
                                      fontSize: 11.5,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  post.title,
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTheme.headingStyle(
                                    fontSize: isCompact ? 17 : 22,
                                    color: Colors.white,
                                    height: 1.4,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  '${post.authorName}  •  ${HtmlContentParser.formatArabicDate(post.date)}  •  ${post.commentCount}',
                                  textAlign: TextAlign.center,
                                  style: AppTheme.metaStyle(
                                    fontSize: 12,
                                    color: Colors.white.withValues(alpha: 0.9),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                Positioned.fill(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: _SliderArrowButton(
                          icon: Icons.chevron_left,
                          onTap: () => _goTo(_currentIndex - 1),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: _SliderArrowButton(
                          icon: Icons.chevron_right,
                          onTap: () => _goTo(_currentIndex + 1),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(widget.posts.length, (i) {
              final active = i == _currentIndex;
              return GestureDetector(
                onTap: () => _goTo(i),
                child: Container(
                  width: 9,
                  height: 9,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: active
                        ? AppColors.primaryBrown
                        : AppColors.borderLight,
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _SliderArrowButton extends StatelessWidget {
  const _SliderArrowButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.black.withValues(alpha: 0.32),
          border: Border.all(color: Colors.white, width: 1.5),
        ),
        child: Icon(icon, color: Colors.white, size: 22),
      ),
    );
  }
}

/// Classic blog card matching the 2-column showcase blocks on the homepage & archives.
class ClassicPostCard extends StatelessWidget {
  const ClassicPostCard({
    super.key,
    required this.post,
    required this.onTap,
    this.showExcerpt = true,
  });

  final BlogPost post;
  final VoidCallback onTap;
  final bool showExcerpt;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PostThumbnail(post: post, height: 165),
          const SizedBox(height: 12),
          Text(
            post.title,
            textAlign: TextAlign.center,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: AppTheme.headingStyle(
              fontSize: 16.5,
              color: AppColors.textPrimary,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 6),
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: AppColors.borderLight),
                bottom: BorderSide(color: AppColors.borderLight),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    post.authorName,
                    style: AppTheme.metaStyle(fontSize: 11.5),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 6),
                const Text('•', style: TextStyle(color: AppColors.textMeta)),
                const SizedBox(width: 6),
                Text(
                  HtmlContentParser.formatArabicDate(post.date),
                  style: AppTheme.metaStyle(fontSize: 11.5),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.chat_bubble_outline,
                  size: 13,
                  color: AppColors.textMeta,
                ),
                const SizedBox(width: 3),
                Text(
                  '${post.commentCount}',
                  style: AppTheme.metaStyle(fontSize: 11.5),
                ),
              ],
            ),
          ),
          if (showExcerpt && post.excerpt.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              post.excerpt,
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.bodyStyle(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: AppColors.textExcerpt,
                height: 1.65,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Tall modern overlay card matching the 3-column "علم الحديث عند الشيعة" section.
class OverlayPostCard extends StatelessWidget {
  const OverlayPostCard({super.key, required this.post, required this.onTap});

  final BlogPost post;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 290,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (post.featuredImageUrl != null &&
                post.featuredImageUrl!.isNotEmpty)
              Image.network(
                post.featuredImageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) =>
                    Container(color: const Color(0xFF9EA4AB)),
              )
            else
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFE6E9ED), Color(0xFF7B8086)],
                  ),
                ),
              ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.72),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  color: AppColors.primaryBrown,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 3,
                  ),
                  child: Text(
                    post.primaryCategoryName,
                    style: AppTheme.metaStyle(
                      fontSize: 11,
                      color: Colors.white,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 18,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    post.title,
                    textAlign: TextAlign.center,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.headingStyle(
                      fontSize: 16,
                      color: Colors.white,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    post.authorName,
                    style: AppTheme.metaStyle(
                      fontSize: 11.5,
                      color: Colors.white.withValues(alpha: 0.88),
                    ),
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
