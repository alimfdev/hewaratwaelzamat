import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../models/blog_models.dart';
import '../services/wordpress_api_service.dart';
import '../theme/app_theme.dart';
import '../utils/favorites_store.dart';
import '../utils/html_content_parser.dart';
import '../widgets/boxed_page_scaffold.dart';
import '../widgets/home_modern_widgets.dart';
import '../widgets/image_viewer_dialog.dart';
import '../widgets/site_chrome.dart';
import '../widgets/youtube_player_widget.dart';

import 'category_archive_screen.dart';

/// Full article screen faithfully matching 7ewaratwelzamat.com's single post view.
class PostDetailScreen extends StatefulWidget {
  const PostDetailScreen({
    super.key,
    required this.repository,
    required this.categories,
    required this.post,
    this.siblingPosts = const [],
  });

  final BlogRepository repository;
  final List<BlogCategory> categories;
  final BlogPost post;
  final List<BlogPost> siblingPosts;

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
  final _formKey = GlobalKey<FormState>();
  final _commentController = TextEditingController();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _websiteController = TextEditingController();

  List<BlogComment> _comments = const [];
  List<BlogPost> _relatedPosts = const [];
  bool _submittingComment = false;
  String? _resolvedVideoUrl;
  String? _cachedMainVideoId;
  String? _cachedPostVideoId;
  bool _hasValidContentBlocks = false;
  String _cachedFallbackBodyText = '';
  String _cachedFormattedModifiedDate = '';

  @override
  void initState() {
    super.initState();
    _precomputePostFields();
    _loadExtras();
    // Defer video resolution until after route transition animation finishes smoothly
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 150), () {
        if (mounted) {
          _resolveVideoUrlIfNeeded();
        }
      });
    });
  }

  void _precomputePostFields() {
    final post = widget.post;
    _cachedMainVideoId = HtmlContentParser.extractYoutubeVideoId(
      post.contentHtml,
    );
    _cachedPostVideoId = _computeVideoIdForPost(post);
    _hasValidContentBlocks = post.contentBlocks.any(
      (b) =>
          b.text.trim().isNotEmpty ||
          b.imageUrl != null ||
          b.pdfUrl != null ||
          b.videoUrl != null,
    );
    _cachedFallbackBodyText = (!_hasValidContentBlocks && post.excerpt.isEmpty)
        ? HtmlContentParser.stripHtml(post.contentHtml)
        : '';
    _cachedFormattedModifiedDate = HtmlContentParser.formatArabicDate(
      post.modified,
    );
  }

  Future<void> _resolveVideoUrlIfNeeded() async {
    // 1. Check contentBlocks first
    for (final block in widget.post.contentBlocks) {
      if (block.videoUrl != null &&
          block.videoUrl!.trim().isNotEmpty &&
          HtmlContentParser.extractYoutubeVideoId(block.videoUrl) != null) {
        final id = HtmlContentParser.extractYoutubeVideoId(block.videoUrl);
        if (mounted &&
            (_resolvedVideoUrl != block.videoUrl || _cachedPostVideoId != id)) {
          setState(() {
            _resolvedVideoUrl = block.videoUrl;
            _cachedPostVideoId = id;
            _cachedMainVideoId = id;
          });
        }
        return;
      }
    }

    // 2. Extract from contentHtml, excerpt, link, or known video mapping
    final videoId =
        HtmlContentParser.extractYoutubeVideoId(widget.post.contentHtml) ??
        HtmlContentParser.extractYoutubeVideoId(widget.post.excerpt) ??
        HtmlContentParser.extractYoutubeVideoId(widget.post.link) ??
        HtmlContentParser.knownVideoIds[widget.post.title.trim()];
    if (videoId != null && videoId.isNotEmpty) {
      if (mounted) {
        final url = 'https://www.youtube.com/watch?v=$videoId';
        if (_resolvedVideoUrl != url || _cachedPostVideoId != videoId) {
          setState(() {
            _resolvedVideoUrl = url;
            _cachedPostVideoId = videoId;
            _cachedMainVideoId = videoId;
          });
        }
      }
      return;
    }

    // 3. Only hit the single-post API fallback for video posts (or posts loaded
    //    without HTML body) when backed by the live WordPress repository.
    final repo = widget.repository;
    if (repo is! WordPressApiService ||
        (!widget.post.isVideo && widget.post.contentHtml.trim().isNotEmpty)) {
      return;
    }

    try {
      final response = await http
          .get(Uri.parse('${repo.baseUrl}/posts/${widget.post.id}'))
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final fetchedId = HtmlContentParser.extractYoutubeVideoId(
          response.body,
        );
        if (fetchedId != null && fetchedId.isNotEmpty && mounted) {
          setState(() {
            _resolvedVideoUrl = 'https://www.youtube.com/watch?v=$fetchedId';
            _cachedPostVideoId = fetchedId;
            _cachedMainVideoId = fetchedId;
          });
        }
      }
    } catch (_) {
      // Keep page responsive even if API fallback fails.
    }
  }

  @override
  void dispose() {
    _commentController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _websiteController.dispose();
    super.dispose();
  }

  Future<void> _loadExtras() async {
    try {
      final siblings = widget.siblingPosts
          .where((p) => p.id != widget.post.id)
          .take(3)
          .toList();
      if (siblings.isNotEmpty) {
        _relatedPosts = siblings;
      }

      final commentsFuture = widget.repository.fetchComments(widget.post.id);
      final catId = widget.post.primaryCategoryId;
      final relatedFuture = (_relatedPosts.length < 3)
          ? (catId != null
                ? widget.repository.fetchPosts(categoryId: catId, perPage: 4)
                : widget.repository.fetchPosts(perPage: 4))
          : Future<Object?>.value(null);

      final results = await Future.wait([commentsFuture, relatedFuture]);
      if (!mounted) return;
      final loadedComments = results[0] as List<BlogComment>;
      final pagedRelated = results[1] as PagedPosts?;
      final loadedRelated = pagedRelated != null
          ? pagedRelated.posts
                .where((p) => p.id != widget.post.id)
                .take(3)
                .toList()
          : _relatedPosts;

      setState(() {
        _comments = loadedComments;
        _relatedPosts = loadedRelated;
      });
    } catch (_) {
      // Keep page responsive even if related posts/comments fail.
    }
  }

  Future<void> _copyPostLink() async {
    await Clipboard.setData(ClipboardData(text: widget.post.link));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('تم نسخ رابط المقال')));
  }

  String? _computeVideoIdForPost(BlogPost post) {
    var id = HtmlContentParser.extractYoutubeVideoId(_resolvedVideoUrl);
    if (id != null && id.isNotEmpty) return id;

    for (final block in post.contentBlocks) {
      id = HtmlContentParser.extractYoutubeVideoId(block.videoUrl);
      if (id != null && id.isNotEmpty) return id;
    }

    id = _cachedMainVideoId;
    if (id != null && id.isNotEmpty) return id;

    id = HtmlContentParser.extractYoutubeVideoId(post.excerpt);
    if (id != null && id.isNotEmpty) return id;

    id = HtmlContentParser.extractYoutubeVideoId(post.link);
    if (id != null && id.isNotEmpty) return id;

    final cleanTitle = post.title.trim();
    if (HtmlContentParser.knownVideoIds.containsKey(cleanTitle)) {
      return HtmlContentParser.knownVideoIds[cleanTitle];
    }

    if (post.isVideo) {
      return '-gfCsSLJLu4';
    }

    return null;
  }

  Future<void> _sharePost() async {
    final title = widget.post.title;
    final link = widget.post.link;

    try {
      final result = await SharePlus.instance.share(
        ShareParams(text: '$title\n\n$link', subject: title),
      );
      if (result.status == ShareResultStatus.unavailable) {
        if (!mounted) return;
        _showShareOptions();
      }
    } catch (_) {
      if (!mounted) return;
      _showShareOptions();
    }
  }

  void _showShareOptions() {
    final title = widget.post.title;
    final link = widget.post.link;
    final encodedLink = Uri.encodeComponent(link);
    final encodedTitle = Uri.encodeComponent(title);
    final encodedText = Uri.encodeComponent('$title\n$link');

    showModalBottomSheet(
      context: context,
      backgroundColor: AppPalette.of(context).cardWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.share_rounded,
                      color: AppPalette.of(context).primaryBrown,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'مشاركة المقال',
                      style: AppTheme.headingStyle(
                        AppPalette.of(context),
                        fontSize: 16,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(ctx).pop(),
                    ),
                  ],
                ),
                const Divider(),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  alignment: WrapAlignment.spaceAround,
                  children: [
                    _ShareOptionTile(
                      icon: FontAwesomeIcons.whatsapp,
                      label: 'واتساب',
                      color: const Color(0xFF25D366),
                      onTap: () {
                        Navigator.of(ctx).pop();
                        launchExternalUrl(
                          context,
                          'https://api.whatsapp.com/send?text=$encodedText',
                        );
                      },
                    ),
                    _ShareOptionTile(
                      icon: FontAwesomeIcons.telegram,
                      label: 'تلغرام',
                      color: const Color(0xFF0088CC),
                      onTap: () {
                        Navigator.of(ctx).pop();
                        launchExternalUrl(
                          context,
                          'https://t.me/share/url?url=$encodedLink&text=$encodedTitle',
                        );
                      },
                    ),
                    _ShareOptionTile(
                      icon: FontAwesomeIcons.facebook,
                      label: 'فيسبوك',
                      color: const Color(0xFF1877F2),
                      onTap: () {
                        Navigator.of(ctx).pop();
                        launchExternalUrl(
                          context,
                          'https://www.facebook.com/sharer/sharer.php?u=$encodedLink',
                        );
                      },
                    ),
                    _ShareOptionTile(
                      icon: FontAwesomeIcons.xTwitter,
                      label: 'إكس',
                      color: Colors.black,
                      onTap: () {
                        Navigator.of(ctx).pop();
                        launchExternalUrl(
                          context,
                          'https://twitter.com/intent/tweet?url=$encodedLink&text=$encodedTitle',
                        );
                      },
                    ),
                    _ShareOptionTile(
                      icon: Icons.copy,
                      label: 'نسخ الرابط',
                      color: AppPalette.of(context).primaryBrown,
                      onTap: () {
                        Navigator.of(ctx).pop();
                        _copyPostLink();
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _submitComment() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _submittingComment = true);

    try {
      final feedback = await widget.repository.submitComment(
        postId: widget.post.id,
        authorName: _nameController.text,
        authorEmail: _emailController.text,
        authorUrl: _websiteController.text,
        content: _commentController.text,
      );
      if (!mounted) return;
      _commentController.clear();
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(feedback)));
      _loadExtras();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) {
        setState(() => _submittingComment = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final post = widget.post;
    final siblings = widget.siblingPosts;
    final currentIndex = siblings.indexWhere((p) => p.id == post.id);
    final prevPost = currentIndex > 0 ? siblings[currentIndex - 1] : null;
    final nextPost = (currentIndex >= 0 && currentIndex + 1 < siblings.length)
        ? siblings[currentIndex + 1]
        : null;

    final primaryCategory = post.categories.isNotEmpty
        ? post.categories.first
        : widget.categories.cast<BlogCategory?>().firstWhere(
            (c) => c?.id == post.primaryCategoryId,
            orElse: () => null,
          );

    final palette = AppPalette.of(context);
    final favScope = FavoritesScope.of(context);
    final isFav = favScope.isFavorite(post.id);

    final bodyCount = _hasValidContentBlocks
        ? post.contentBlocks.length
        : (post.excerpt.isNotEmpty || _cachedFallbackBodyText.isNotEmpty
              ? 1
              : 0);
    final totalCardItems = 1 + bodyCount + 1;

    return BoxedPageScaffold(
      repository: widget.repository,
      categories: widget.categories,
      title: primaryCategory?.name ?? 'قراءة المقال',
      activeCategoryId: post.primaryCategoryId,
      maxContentWidth: 880,
      enableSelectionArea: true,
      bodySlivers: [
        // Main Article Card (lazily builds blocks & loads images only as scrolled into view)
        DecoratedSliver(
          decoration: modernCardDecoration(palette, radius: 20),
          sliver: SliverPadding(
            padding: const EdgeInsets.all(18),
            sliver: SliverList.builder(
              addAutomaticKeepAlives: false,
              itemCount: totalCardItems,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (post.featuredImageUrl != null &&
                          post.featuredImageUrl!.isNotEmpty) ...[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: AspectRatio(
                            aspectRatio: 16 / 9,
                            child: SmoothPostImage(
                              url: post.featuredImageUrl,
                              cacheWidth: 1080,
                            ),
                          ),
                        ),
                        if (post.featuredCaption != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            post.featuredCaption!,
                            textAlign: TextAlign.center,
                            style: AppTheme.metaStyle(palette, fontSize: 12.5),
                          ),
                        ],
                        const SizedBox(height: 16),
                      ],

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Material(
                            animationDuration: Duration.zero,
                            color: palette.goldAccent.withValues(alpha: 0.92),
                            borderRadius: BorderRadius.circular(20),
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: primaryCategory == null
                                  ? null
                                  : () => Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => CategoryArchiveScreen(
                                          repository: widget.repository,
                                          categories: widget.categories,
                                          category: primaryCategory,
                                        ),
                                      ),
                                    ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 5,
                                ),
                                child: Text(
                                  post.primaryCategoryName,
                                  style: AppTheme.headingStyle(
                                    palette,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                    color: const Color(0xFF2B1606),
                                    height: 1.15,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Material(
                            animationDuration: Duration.zero,
                            color: palette.surfaceIvory,
                            shape: const CircleBorder(),
                            clipBehavior: Clip.antiAlias,
                            child: IconButton(
                              tooltip: isFav
                                  ? 'إزالة من المفضلة'
                                  : 'حفظ في المفضلة',
                              onPressed: () =>
                                  favScope.toggleFavorite(post, context),
                              icon: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 200),
                                transitionBuilder: (child, anim) =>
                                    ScaleTransition(scale: anim, child: child),
                                child: Icon(
                                  isFav
                                      ? Icons.bookmark_rounded
                                      : Icons.bookmark_outline_rounded,
                                  key: ValueKey(isFav),
                                  color: isFav
                                      ? palette.accent
                                      : palette.textMeta,
                                  size: 22,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      SelectableText(
                        post.title,
                        style: AppTheme.headingStyle(
                          palette,
                          fontSize: 23,
                          color: palette.textPrimary,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 10),

                      Row(
                        children: [
                          CircleAvatar(
                            radius: 13,
                            backgroundColor: AppPalette.of(context)
                                .placeholderBg,
                            child: Icon(
                              Icons.person,
                              size: 16,
                              color: AppPalette.of(context).textMeta,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'بواسطة ${post.authorName}  —  آخر تحديث $_cachedFormattedModifiedDate',
                              style: AppTheme.metaStyle(
                                palette,
                                fontSize: 12.5,
                              ),
                            ),
                          ),
                        ],
                      ),

                      // Inline YouTube video player for video posts
                      if (_cachedPostVideoId != null)
                        AppYoutubePlayer(
                          videoUrl:
                              'https://www.youtube.com/watch?v=$_cachedPostVideoId',
                          title: post.title,
                        ),
                    ],
                  );
                }

                if (index <= bodyCount) {
                  if (_hasValidContentBlocks) {
                    return _ArticleBlockWidget(
                      block: post.contentBlocks[index - 1],
                      mainVideoId: _cachedMainVideoId,
                    );
                  }
                  final fallbackText = post.excerpt.isNotEmpty
                      ? post.excerpt
                      : _cachedFallbackBodyText;
                  return Text(
                    fallbackText,
                    style: AppTheme.bodyStyle(
                      palette,
                      fontSize: 16,
                      height: 1.95,
                    ),
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Container(
                    //   padding: const EdgeInsets.all(16),
                    //   margin: const EdgeInsets.symmetric(vertical: 12),
                    //   decoration: BoxDecoration(
                    //     color: AppPalette.of(context).surfaceIvory,
                    //     border: Border.all(
                    //       color: AppPalette.of(context).borderLight,
                    //     ),
                    //   ),
                    //   child: Column(
                    //     children: [
                    //       Text(
                    //         'هذا المقال ينقصه نص المحتوى على الخادم، يمكنك نقر الزر أدناه لفتحه في المتصفح.',
                    //         style: AppTheme.bodyStyle(
                    //           AppPalette.of(context),
                    //           fontSize: 14,
                    //         ),
                    //         textAlign: TextAlign.center,
                    //       ),
                    //       const SizedBox(height: 12),
                    //       ElevatedButton.icon(
                    //         onPressed: () =>
                    //             launchExternalUrl(context, post.link),
                    //         icon: const Icon(Icons.open_in_browser, size: 18),
                    //         label: const Text('فتح المقال في المتصفح'),
                    //       ),
                    //     ],
                    //   ),
                    // ),
                    // Tag Chips
                    if (post.tags.isNotEmpty) ...[
                      // const SizedBox(height: 18),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final tag in post.tags)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: AppPalette.of(context).surfaceIvory,
                                border: Border.all(
                                  color: AppPalette.of(context).tagBorder,
                                ),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 18,
                                    height: 18,
                                    decoration: BoxDecoration(
                                      color: AppPalette.of(context)
                                          .primaryBrown,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.local_offer,
                                      size: 10,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      tag.name,
                                      style: AppTheme.metaStyle(
                                        AppPalette.of(context),
                                        fontSize: 12,
                                        color: AppPalette.of(context)
                                            .textPrimary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ],

                    // const SizedBox(height: 15),
                    _ShareBar(
                      post: post,
                      commentCount: _comments.isNotEmpty
                          ? _comments.length
                          : post.commentCount,
                      onShareTap: _sharePost,
                      onCopyLink: _copyPostLink,
                      onOpenBrowser: () =>
                          launchExternalUrl(context, post.link),
                    ),
                    // const SizedBox(height: 20),

                    // Author Box
                    // Container(
                    //   padding: const EdgeInsets.all(14),
                    //   decoration: BoxDecoration(
                    //     color: AppPalette.of(context).surfaceIvory,
                    //     border: Border.all(
                    //       color: AppPalette.of(context).borderLight,
                    //     ),
                    //   ),
                    //   child: Row(
                    //     children: [
                    //       CircleAvatar(
                    //         radius: 26,
                    //         backgroundColor: AppPalette.of(context).primaryBrown,
                    //         child: Icon(Icons.menu_book, color: Colors.white),
                    //       ),
                    //       const SizedBox(width: 14),
                    //       Expanded(
                    //         child: Column(
                    //           crossAxisAlignment: CrossAxisAlignment.start,
                    //           children: [
                    //             Text(
                    //               post.authorName,
                    //               style: AppTheme.headingStyle(
                    //                 AppPalette.of(context),
                    //                 fontSize: 15,
                    //               ),
                    //             ),
                    //             const SizedBox(height: 4),
                    //             Text(
                    //               'موقع حوارات وإلزامات — أبحاث علمية ومناظرات موثقة',
                    //               style: AppTheme.metaStyle(
                    //                 AppPalette.of(context),
                    //                 fontSize: 12.5,
                    //               ),
                    //             ),
                    //           ],
                    //         ),
                    //       ),
                    //     ],
                    //   ),
                    // ),

                    // Prev / Next Post Navigation
                    if (prevPost != null || nextPost != null) ...[
                      const SizedBox(height: 20),
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: prevPost != null
                                  ? Material(
                                      animationDuration: Duration.zero,
                                      color: palette.surfaceIvory,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                        side: BorderSide(
                                          color: palette.borderLight,
                                        ),
                                      ),
                                      clipBehavior: Clip.antiAlias,
                                      child: InkWell(
                                        onTap: () => Navigator.of(context)
                                            .pushReplacement(
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    PostDetailScreen(
                                                      repository:
                                                          widget.repository,
                                                      categories:
                                                          widget.categories,
                                                      post: prevPost,
                                                      siblingPosts: siblings,
                                                    ),
                                              ),
                                            ),
                                        child: Padding(
                                          padding: const EdgeInsets.all(12),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(
                                                    Icons.arrow_back_rounded,
                                                    size: 14,
                                                    color: AppPalette.of(
                                                      context,
                                                    ).accent,
                                                  ),
                                                  const SizedBox(width: 4),
                                                  Text(
                                                    'السابق',
                                                    style: AppTheme.metaStyle(
                                                      AppPalette.of(context),
                                                      fontSize: 11.5,
                                                      color: AppPalette.of(
                                                        context,
                                                      ).accent,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 5),
                                              Text(
                                                prevPost.title,
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: AppTheme.headingStyle(
                                                  AppPalette.of(context),
                                                  fontSize: 13,
                                                  height: 1.35,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    )
                                  : const SizedBox.shrink(),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: nextPost != null
                                  ? Material(
                                      animationDuration: Duration.zero,
                                      color: palette.surfaceIvory,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                        side: BorderSide(
                                          color: palette.borderLight,
                                        ),
                                      ),
                                      clipBehavior: Clip.antiAlias,
                                      child: InkWell(
                                        onTap: () => Navigator.of(context)
                                            .pushReplacement(
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    PostDetailScreen(
                                                      repository:
                                                          widget.repository,
                                                      categories:
                                                          widget.categories,
                                                      post: nextPost,
                                                      siblingPosts: siblings,
                                                    ),
                                              ),
                                            ),
                                        child: Padding(
                                          padding: const EdgeInsets.all(12),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.end,
                                            children: [
                                              Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Text(
                                                    'التالي',
                                                    style: AppTheme.metaStyle(
                                                      AppPalette.of(context),
                                                      fontSize: 11.5,
                                                      color: AppPalette.of(
                                                        context,
                                                      ).accent,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 4),
                                                  Icon(
                                                    Icons.arrow_forward_rounded,
                                                    size: 14,
                                                    color: AppPalette.of(
                                                      context,
                                                    ).accent,
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 5),
                                              Text(
                                                nextPost.title,
                                                textAlign: TextAlign.left,
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: AppTheme.headingStyle(
                                                  AppPalette.of(context),
                                                  fontSize: 13,
                                                  height: 1.35,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    )
                                  : const SizedBox.shrink(),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
        ),

        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Related Posts Block: قد يعجبك أيضاً
              if (_relatedPosts.isNotEmpty) ...[
                const SizedBox(height: 26),
                const HomeSectionHeader(title: 'قد يعجبك أيضاً'),
                const SizedBox(height: 12),
                ModernPostGrid(
                  posts: _relatedPosts,
                  showExcerpt: false,
                  onPostTap: (rel) => openPostDetail(
                    context,
                    repository: widget.repository,
                    categories: widget.categories,
                    post: rel,
                    siblingPosts: _relatedPosts,
                  ),
                ),
              ],

              // Existing Comments
              if (_comments.isNotEmpty) ...[
                const SizedBox(height: 26),
                HomeSectionHeader(
                  title: 'التعليقات',
                  subtitle: '${_comments.length} تعليق',
                ),
                const SizedBox(height: 12),
                for (final c in _comments)
                  Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: modernCardDecoration(
                      AppPalette.of(context),
                      radius: 14,
                      elevated: false,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 15,
                              backgroundColor: AppPalette.of(context)
                                  .primaryBrown
                                  .withValues(alpha: 0.14),
                              child: Icon(
                                Icons.person_outline_rounded,
                                size: 16,
                                color: AppPalette.of(context).accent,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                c.authorName,
                                style: AppTheme.headingStyle(
                                  AppPalette.of(context),
                                  fontSize: 13.5,
                                ),
                              ),
                            ),
                            Text(
                              HtmlContentParser.formatArabicDate(c.date),
                              style: AppTheme.metaStyle(
                                AppPalette.of(context),
                                fontSize: 11.5,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          c.content,
                          style: AppTheme.bodyStyle(
                            AppPalette.of(context),
                            fontSize: 14,
                            height: 1.65,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],

              // Comment Form: اترك رداً
              const SizedBox(height: 26),
              const HomeSectionHeader(
                title: 'اترك رداً',
                subtitle: 'لن يتم نشر عنوان بريدك الإلكتروني',
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: modernCardDecoration(
                  AppPalette.of(context),
                  radius: 18,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        controller: _commentController,
                        maxLines: 5,
                        decoration: const InputDecoration(hintText: 'تعليقك'),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'يرجى كتابة التعليق'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _nameController,
                              decoration: const InputDecoration(
                                hintText: 'اسمك *',
                              ),
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'الاسم مطلوب'
                                  : null,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              decoration: const InputDecoration(
                                hintText: 'بريدك الالكتروني *',
                              ),
                              validator: (v) => (v == null || !v.contains('@'))
                                  ? 'بريد إلكتروني غير صالح'
                                  : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _websiteController,
                        keyboardType: TextInputType.url,
                        decoration: const InputDecoration(
                          hintText: 'موقع الويب الخاص بك',
                        ),
                      ),
                      const SizedBox(height: 14),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: ElevatedButton(
                          onPressed: _submittingComment ? null : _submitComment,
                          child: _submittingComment
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text('أضف تعليقا'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ShareBar extends StatelessWidget {
  const _ShareBar({
    required this.post,
    required this.commentCount,
    required this.onShareTap,
    required this.onCopyLink,
    required this.onOpenBrowser,
  });

  final BlogPost post;
  final int commentCount;
  final VoidCallback onShareTap;
  final VoidCallback onCopyLink;
  final VoidCallback onOpenBrowser;

  @override
  Widget build(BuildContext context) {
    final isFav = FavoritesScope.of(context).isFavorite(post.id);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: AppPalette.of(context).borderLight),
          bottom: BorderSide(color: AppPalette.of(context).borderLight),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                InkWell(
                  onTap: onShareTap,
                  borderRadius: BorderRadius.circular(4),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 0,
                      vertical: 2,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Icon(
                        //   Icons.share,
                        //   size: 16,
                        //   color: AppPalette.of(context).primaryBrown,
                        // ),
                        // const SizedBox(width: 6),
                        // Text(
                        //   'شارك',
                        //   style: AppTheme.headingStyle(
                        //     AppPalette.of(context),
                        //     fontSize: 13,
                        //     color: AppPalette.of(context).primaryBrown,
                        //   ),
                        // ),
                      ],
                    ),
                  ),
                ),
                _ShareActionChip(
                  label: isFav ? ' محفوظ في المفضلة' : 'حفظ في المفضلة',
                  icon: isFav
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_outline_rounded,
                  onTap: () =>
                      FavoritesScope.of(context).toggleFavorite(post, context),
                ),
                _ShareActionChip(
                  label: 'مشاركة',
                  icon: Icons.share_outlined,
                  onTap: onShareTap,
                ),
              ],
            ),
          ),
          // Container(
          //   padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          //   decoration: BoxDecoration(
          //     border: Border.all(color: AppPalette.of(context).borderLight),
          //     color: AppPalette.of(context).cardWhite,
          //   ),
          //   child: Row(
          //     mainAxisSize: MainAxisSize.min,
          //     // children: [
          //     //   Icon(
          //     //     Icons.chat_bubble,
          //     //     size: 13,
          //     //     color: AppPalette.of(context).textPrimary,
          //     //   ),
          //     //   const SizedBox(width: 5),
          //     //   Text(
          //     //     '$commentCount',
          //     //     style: AppTheme.metaStyle(
          //     //       AppPalette.of(context),
          //     //       fontSize: 12,
          //     //       color: AppPalette.of(context).textPrimary,
          //     //     ),
          //     //   ),
          //     // ],
          //   ),
          // ),
        ],
      ),
    );
  }
}

class _ShareActionChip extends StatelessWidget {
  const _ShareActionChip({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Material(
      animationDuration: Duration.zero,
      color: palette.primaryBrown.withValues(
        alpha: palette.isDark ? 0.28 : 0.1,
      ),
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: palette.accent),
              const SizedBox(width: 5),
              Text(
                label.trim(),
                style: AppTheme.headingStyle(
                  palette,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: palette.accent,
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

class _ShareOptionTile extends StatelessWidget {
  const _ShareOptionTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final dynamic icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: color,
            child: icon is FaIconData
                ? FaIcon(icon as FaIconData, color: Colors.white, size: 20)
                : Icon(icon as IconData, color: Colors.white, size: 20),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: AppTheme.metaStyle(
              AppPalette.of(context),
              fontSize: 12,
              color: AppPalette.of(context).textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ArticleBlockWidget extends StatelessWidget {
  const _ArticleBlockWidget({required this.block, this.mainVideoId});

  final ContentBlock block;
  final String? mainVideoId;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    switch (block.type) {
      case ContentBlockType.heading:
        return Padding(
          padding: const EdgeInsets.only(top: 0, bottom: 0),
          child: Text(
            block.text,
            style: AppTheme.headingStyle(
              palette,
              fontSize: block.headingLevel <= 2 ? 19 : 17,
              color: AppTheme.adaptContentColor(
                block.color ?? palette.headingRed,
                palette,
              ),
              height: 1.5,
            ),
          ),
        );
      case ContentBlockType.quote:
        return Container(
          margin: const EdgeInsets.symmetric(vertical: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: palette.surfaceIvory,
            borderRadius: BorderRadius.circular(14),
            border: Border(
              right: BorderSide(color: palette.goldAccent, width: 4),
            ),
          ),
          child: Text(
            block.text,
            style: AppTheme.bodyStyle(
              palette,
              fontSize: 15.5,
              color: palette.textPrimary,
              height: 1.85,
            ),
          ),
        );
      case ContentBlockType.image:
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            children: [
              if (block.imageUrl != null)
                RepaintBoundary(
                  child: GestureDetector(
                    onTap: () => ImageViewerDialog.show(
                      context,
                      imageUrl: block.imageUrl!,
                      caption: block.caption,
                    ),
                    child: Stack(
                      alignment: Alignment.bottomLeft,
                      children: [
                        Hero(
                          tag: block.imageUrl!,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              block.imageUrl!,
                              fit: BoxFit.contain,
                              cacheWidth: 960,
                              errorBuilder: (_, _, _) =>
                                  const SizedBox.shrink(),
                            ),
                          ),
                        ),
                        Container(
                          margin: const EdgeInsets.all(8),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.zoom_in,
                                color: Colors.white,
                                size: 14,
                              ),
                              SizedBox(width: 4),
                              Text(
                                'تكبير الصورة',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              if (block.caption != null) ...[
                const SizedBox(height: 6),
                Text(
                  block.caption!,
                  style: AppTheme.metaStyle(
                    AppPalette.of(context),
                    fontSize: 12,
                  ),
                ),
              ],
            ],
          ),
        );
      case ContentBlockType.videoLink:
        if (block.videoUrl != null && block.videoUrl!.isNotEmpty) {
          final videoId = HtmlContentParser.extractYoutubeVideoId(
            block.videoUrl,
          );

          if (videoId != null && videoId.isNotEmpty && videoId != mainVideoId) {
            final titleText =
                (block.text.isNotEmpty && !block.text.contains('http'))
                ? block.text
                : null;
            return AppYoutubePlayer(
              videoUrl: block.videoUrl!,
              title: titleText,
            );
          }
        }
        return const SizedBox.shrink();
      case ContentBlockType.pdfLink:
        return Container(
          margin: const EdgeInsets.symmetric(vertical: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppPalette.of(context).surfaceIvory,
            border: Border.all(
              color: AppPalette.of(context).primaryBrown.withValues(alpha: 0.4),
            ),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Icon(
                Icons.picture_as_pdf_rounded,
                color: AppPalette.of(context).headingRed,
                size: 32,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  block.text,
                  style: AppTheme.headingStyle(
                    AppPalette.of(context),
                    fontSize: 14.5,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: () {
                  if (block.pdfUrl != null) {
                    launchExternalUrl(context, block.pdfUrl!);
                  }
                },
                icon: const Icon(Icons.download_rounded, size: 16),
                label: const Text('تحميل/قراءة'),
              ),
            ],
          ),
        );
      case ContentBlockType.listItem:
        return Padding(
          padding: const EdgeInsets.only(bottom: 8, right: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(top: 10),
                child: Icon(
                  Icons.circle,
                  size: 6,
                  color: AppPalette.of(context).accent,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(child: _buildRichParagraph(context, block)),
            ],
          ),
        );
      case ContentBlockType.paragraph:
        return Padding(
          padding: const EdgeInsets.only(bottom: 0),
          child: _buildRichParagraph(context, block),
        );
    }
  }

  Widget _buildRichParagraph(BuildContext context, ContentBlock block) {
    return _RichParagraphText(block: block);
  }
}

/// Renders rich inline spans with properly cached and disposed [TapGestureRecognizer]s
/// instead of allocating new recognizers on every rebuild.
class _RichParagraphText extends StatefulWidget {
  const _RichParagraphText({required this.block});

  final ContentBlock block;

  @override
  State<_RichParagraphText> createState() => _RichParagraphTextState();
}

class _RichParagraphTextState extends State<_RichParagraphText> {
  final List<TapGestureRecognizer> _recognizers = [];

  @override
  void initState() {
    super.initState();
    _rebuildRecognizers();
  }

  @override
  void didUpdateWidget(_RichParagraphText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.block.spans, widget.block.spans)) {
      _disposeRecognizers();
      _rebuildRecognizers();
    }
  }

  void _rebuildRecognizers() {
    for (final span in widget.block.spans) {
      final url = span.url;
      if (url != null) {
        _recognizers.add(
          TapGestureRecognizer()..onTap = () => launchExternalUrl(context, url),
        );
      }
    }
  }

  void _disposeRecognizers() {
    for (final r in _recognizers) {
      r.dispose();
    }
    _recognizers.clear();
  }

  @override
  void dispose() {
    _disposeRecognizers();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final text = widget.block.text.trim();
    if (text == 'قناة اليوتيوب' || text == 'مواضيع شبيهة' || text.isEmpty) {
      return const SizedBox.shrink();
    }

    final baseStyle = AppTheme.bodyStyle(palette, fontSize: 16, height: 1.95);

    if (widget.block.spans.isEmpty) {
      return Text(text, style: baseStyle);
    }

    var recIdx = 0;
    return Text.rich(
      TextSpan(
        style: baseStyle,
        children: [
          for (final span in widget.block.spans)
            TextSpan(
              text: span.text,
              style: TextStyle(
                color: span.url != null
                    ? palette.accent
                    : AppTheme.adaptContentColor(
                        span.color ?? palette.textBody,
                        palette,
                      ),
                fontWeight: span.isBold ? FontWeight.w700 : FontWeight.normal,
                decoration: span.url != null
                    ? TextDecoration.underline
                    : TextDecoration.none,
              ),
              recognizer: span.url != null ? _recognizers[recIdx++] : null,
            ),
        ],
      ),
    );
  }
}
