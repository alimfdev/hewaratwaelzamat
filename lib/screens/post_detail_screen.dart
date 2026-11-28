import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../models/blog_models.dart';
import '../services/wordpress_api_service.dart';
import '../theme/app_theme.dart';
import '../utils/html_content_parser.dart';
import '../widgets/boxed_page_scaffold.dart';
import '../widgets/post_cards.dart';
import '../widgets/site_chrome.dart';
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

  @override
  void initState() {
    super.initState();
    _loadExtras();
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
      final commentsFuture = widget.repository.fetchComments(widget.post.id);
      final catId = widget.post.primaryCategoryId;
      final relatedFuture = catId != null
          ? widget.repository.fetchPosts(categoryId: catId, perPage: 4)
          : widget.repository.fetchPosts(perPage: 4);

      final results = await Future.wait([commentsFuture, relatedFuture]);
      if (!mounted) return;
      final loadedComments = results[0] as List<BlogComment>;
      final loadedRelated = (results[1] as PagedPosts).posts
          .where((p) => p.id != widget.post.id)
          .take(3)
          .toList();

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

    return BoxedPageScaffold(
      repository: widget.repository,
      categories: widget.categories,
      activeCategoryId: post.primaryCategoryId,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Breadcrumb
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 6,
              runSpacing: 4,
              children: [
                InkWell(
                  onTap: () => Navigator.of(context).popUntil((r) => r.isFirst),
                  child: Text(
                    'الصفحة الرئيسية',
                    style: AppTheme.metaStyle(
                      fontSize: 12.5,
                      color: AppColors.primaryBrown,
                    ),
                  ),
                ),
                const Text('‹', style: TextStyle(color: AppColors.textMeta)),
                if (primaryCategory != null) ...[
                  InkWell(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => CategoryArchiveScreen(
                          repository: widget.repository,
                          categories: widget.categories,
                          category: primaryCategory,
                        ),
                      ),
                    ),
                    child: Text(
                      primaryCategory.name,
                      style: AppTheme.metaStyle(
                        fontSize: 12.5,
                        color: AppColors.primaryBrown,
                      ),
                    ),
                  ),
                  const Text('‹', style: TextStyle(color: AppColors.textMeta)),
                ],
                Text(
                  post.title,
                  style: AppTheme.metaStyle(fontSize: 12.5),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),

          const MinbarPromoBanner(),

          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.cardWhite,
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (post.featuredImageUrl != null &&
                    post.featuredImageUrl!.isNotEmpty) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: Image.network(
                      post.featuredImageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                  ),
                  if (post.featuredCaption != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      post.featuredCaption!,
                      textAlign: TextAlign.center,
                      style: AppTheme.metaStyle(fontSize: 13),
                    ),
                  ],
                  const SizedBox(height: 16),
                ],

                Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    color: AppColors.primaryBrown,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    child: Text(
                      post.primaryCategoryName,
                      style: AppTheme.metaStyle(
                        fontSize: 11.5,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                SelectableText(
                  post.title,
                  style: AppTheme.headingStyle(
                    fontSize: 23,
                    color: AppColors.textPrimary,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 10),

                Row(
                  children: [
                    CircleAvatar(
                      radius: 13,
                      backgroundColor: AppColors.placeholderBg,
                      child: const Icon(
                        Icons.person,
                        size: 16,
                        color: AppColors.textMeta,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'بواسطة ${post.authorName}  —  آخر تحديث ${HtmlContentParser.formatArabicDate(post.modified)}',
                        style: AppTheme.metaStyle(fontSize: 12.5),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),
                _ShareBar(
                  commentCount: _comments.isNotEmpty
                      ? _comments.length
                      : post.commentCount,
                  onCopyLink: _copyPostLink,
                  onOpenBrowser: () => launchExternalUrl(context, post.link),
                ),
                const Divider(height: 28),

                // Native Article Body
                if (post.contentBlocks.isNotEmpty)
                  for (final block in post.contentBlocks)
                    _ArticleBlockWidget(block: block)
                else
                  SelectableText(
                    post.excerpt,
                    style: AppTheme.bodyStyle(fontSize: 16, height: 1.95),
                  ),

                // Tag Chips
                if (post.tags.isNotEmpty) ...[
                  const SizedBox(height: 18),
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
                            color: AppColors.surfaceIvory,
                            border: Border.all(color: AppColors.tagBorder),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 18,
                                height: 18,
                                decoration: const BoxDecoration(
                                  color: AppColors.primaryBrown,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.local_offer,
                                  size: 10,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                tag.name,
                                style: AppTheme.metaStyle(
                                  fontSize: 12,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ],

                const SizedBox(height: 20),
                _ShareBar(
                  commentCount: _comments.isNotEmpty
                      ? _comments.length
                      : post.commentCount,
                  onCopyLink: _copyPostLink,
                  onOpenBrowser: () => launchExternalUrl(context, post.link),
                ),
                const SizedBox(height: 20),

                // Author Box
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceIvory,
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        radius: 26,
                        backgroundColor: AppColors.primaryBrown,
                        child: Icon(Icons.menu_book, color: Colors.white),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              post.authorName,
                              style: AppTheme.headingStyle(fontSize: 15),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'موقع حوارات وإلزامات — أبحاث علمية ومناظرات موثقة',
                              style: AppTheme.metaStyle(fontSize: 12.5),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Prev / Next Post Navigation
                if (prevPost != null || nextPost != null) ...[
                  const SizedBox(height: 20),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: prevPost != null
                            ? InkWell(
                                onTap: () =>
                                    Navigator.of(context).pushReplacement(
                                      MaterialPageRoute(
                                        builder: (_) => PostDetailScreen(
                                          repository: widget.repository,
                                          categories: widget.categories,
                                          post: prevPost,
                                          siblingPosts: siblings,
                                        ),
                                      ),
                                    ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '→ السابق بوست',
                                      style: AppTheme.metaStyle(fontSize: 12),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      prevPost.title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTheme.headingStyle(
                                        fontSize: 13.5,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: nextPost != null
                            ? InkWell(
                                onTap: () =>
                                    Navigator.of(context).pushReplacement(
                                      MaterialPageRoute(
                                        builder: (_) => PostDetailScreen(
                                          repository: widget.repository,
                                          categories: widget.categories,
                                          post: nextPost,
                                          siblingPosts: siblings,
                                        ),
                                      ),
                                    ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      'القادم بوست ←',
                                      style: AppTheme.metaStyle(fontSize: 12),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      nextPost.title,
                                      textAlign: TextAlign.left,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTheme.headingStyle(
                                        fontSize: 13.5,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),

          // Related Posts Block: قد يعجبك ايضا
          if (_relatedPosts.isNotEmpty) ...[
            const SizedBox(height: 20),
            const SectionHeaderBar(title: 'قد يعجبك ايضا'),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.cardWhite,
                border: Border.all(color: AppColors.borderLight),
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final cols = constraints.maxWidth >= 780
                      ? 3
                      : (constraints.maxWidth >= 500 ? 2 : 1);
                  const spacing = 14.0;
                  final itemWidth =
                      (constraints.maxWidth - spacing * (cols - 1)) / cols;
                  return Wrap(
                    spacing: spacing,
                    runSpacing: 16,
                    children: [
                      for (final rel in _relatedPosts)
                        SizedBox(
                          width: itemWidth,
                          child: ClassicPostCard(
                            post: rel,
                            showExcerpt: false,
                            onTap: () => openPostDetail(
                              context,
                              repository: widget.repository,
                              categories: widget.categories,
                              post: rel,
                              siblingPosts: _relatedPosts,
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ],

          // Existing Comments
          if (_comments.isNotEmpty) ...[
            const SizedBox(height: 20),
            SectionHeaderBar(title: 'التعليقات (${_comments.length})'),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.cardWhite,
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Column(
                children: [
                  for (final c in _comments)
                    Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceIvory,
                        border: Border.all(color: AppColors.borderLight),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                c.authorName,
                                style: AppTheme.headingStyle(fontSize: 13.5),
                              ),
                              Text(
                                HtmlContentParser.formatArabicDate(c.date),
                                style: AppTheme.metaStyle(fontSize: 11.5),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            c.content,
                            style: AppTheme.bodyStyle(
                              fontSize: 14,
                              height: 1.65,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],

          // Comment Form: اترك رد
          const SizedBox(height: 20),
          const SectionHeaderBar(title: 'اترك رد'),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.cardWhite,
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'لن يتم نشر عنوان بريدك الإلكتروني.',
                    textAlign: TextAlign.center,
                    style: AppTheme.metaStyle(fontSize: 13),
                  ),
                  const SizedBox(height: 14),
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
                          decoration: const InputDecoration(hintText: 'اسمك *'),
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
    );
  }
}

class _ShareBar extends StatelessWidget {
  const _ShareBar({
    required this.commentCount,
    required this.onCopyLink,
    required this.onOpenBrowser,
  });

  final int commentCount;
  final VoidCallback onCopyLink;
  final VoidCallback onOpenBrowser;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: AppColors.borderLight),
          bottom: BorderSide(color: AppColors.borderLight),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.share,
                    size: 16,
                    color: AppColors.textPrimary,
                  ),
                  const SizedBox(width: 6),
                  Text('شارك', style: AppTheme.headingStyle(fontSize: 13)),
                ],
              ),
              _ShareActionChip(
                label: 'نسخ الرابط',
                icon: Icons.copy,
                onTap: onCopyLink,
              ),
              _ShareActionChip(
                label: 'فتح في المتصفح',
                icon: Icons.open_in_new,
                onTap: onOpenBrowser,
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.borderLight),
              color: Colors.white,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.chat_bubble,
                  size: 13,
                  color: AppColors.textPrimary,
                ),
                const SizedBox(width: 5),
                Text(
                  '$commentCount',
                  style: AppTheme.metaStyle(
                    fontSize: 12,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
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
    return InkWell(
      onTap: onTap,
      child: Container(
        color: AppColors.primaryBrown,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: Colors.white),
            const SizedBox(width: 5),
            Text(
              label,
              style: AppTheme.metaStyle(fontSize: 11.5, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}

class _ArticleBlockWidget extends StatelessWidget {
  const _ArticleBlockWidget({required this.block});

  final ContentBlock block;

  @override
  Widget build(BuildContext context) {
    switch (block.type) {
      case ContentBlockType.heading:
        return Padding(
          padding: const EdgeInsets.only(top: 16, bottom: 8),
          child: SelectableText(
            block.text,
            style: AppTheme.headingStyle(
              fontSize: block.headingLevel <= 2 ? 19 : 17,
              color: block.color ?? AppColors.headingRed,
              height: 1.5,
            ),
          ),
        );
      case ContentBlockType.quote:
        return Container(
          margin: const EdgeInsets.symmetric(vertical: 10),
          padding: const EdgeInsets.all(14),
          decoration: const BoxDecoration(
            color: AppColors.surfaceIvory,
            border: Border(
              right: BorderSide(color: AppColors.primaryBrown, width: 4),
            ),
          ),
          child: SelectableText(
            block.text,
            style: AppTheme.bodyStyle(
              fontSize: 15.5,
              color: AppColors.textPrimary,
              height: 1.85,
            ),
          ),
        );
      case ContentBlockType.image:
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            children: [
              if (block.imageUrl != null)
                Image.network(
                  block.imageUrl!,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              if (block.caption != null) ...[
                const SizedBox(height: 6),
                Text(block.caption!, style: AppTheme.metaStyle(fontSize: 12)),
              ],
            ],
          ),
        );
      case ContentBlockType.videoLink:
        return Container(
          margin: const EdgeInsets.symmetric(vertical: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.footerSocialBg,
            borderRadius: BorderRadius.circular(2),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.play_circle_fill,
                color: AppColors.youtubeRed,
                size: 36,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  block.text,
                  style: AppTheme.headingStyle(
                    fontSize: 14,
                    color: Colors.white,
                  ),
                ),
              ),
              if (block.videoUrl != null)
                ElevatedButton(
                  onPressed: () => launchExternalUrl(context, block.videoUrl!),
                  child: const Text('مشاهدة'),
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
              const Padding(
                padding: EdgeInsets.only(top: 10),
                child: Icon(
                  Icons.circle,
                  size: 6,
                  color: AppColors.primaryBrown,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(child: _buildRichParagraph(context, block)),
            ],
          ),
        );
      case ContentBlockType.paragraph:
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _buildRichParagraph(context, block),
        );
    }
  }

  Widget _buildRichParagraph(BuildContext context, ContentBlock block) {
    if (block.spans.isEmpty) {
      return SelectableText(
        block.text,
        style: AppTheme.bodyStyle(fontSize: 16, height: 1.95),
      );
    }
    return SelectableText.rich(
      TextSpan(
        style: AppTheme.bodyStyle(fontSize: 16, height: 1.95),
        children: [
          for (final span in block.spans)
            TextSpan(
              text: span.text,
              style: TextStyle(
                color: span.color ?? AppColors.textBody,
                fontWeight: span.isBold ? FontWeight.w700 : FontWeight.w500,
                decoration: span.url != null
                    ? TextDecoration.underline
                    : TextDecoration.none,
              ),
              recognizer: span.url != null
                  ? (TapGestureRecognizer()
                      ..onTap = () => launchExternalUrl(context, span.url!))
                  : null,
            ),
        ],
      ),
    );
  }
}
