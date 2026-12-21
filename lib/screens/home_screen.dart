import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/blog_models.dart';
import '../services/wordpress_api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/boxed_page_scaffold.dart';
import '../widgets/post_cards.dart';
import '../widgets/site_chrome.dart';
import 'category_archive_screen.dart';

/// Homepage faithfully reproducing 7ewaratwelzamat.com's curated multi-section layout.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.repository});

  final BlogRepository repository;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late BlogRepository _activeRepo;
  bool _loading = true;
  String? _errorMessage;
  bool _usingSampleFallback = false;

  List<BlogCategory> _categories = const [];
  List<BlogPost> _heroPosts = const [];
  List<BlogPost> _dialoguePosts = const [];
  List<BlogPost> _newsPosts = const [];
  List<BlogPost> _videoTabPosts = const [];
  List<BlogPost> _shiaRefutesPosts = const [];
  List<BlogPost> _clarificationsPosts = const [];
  List<BlogPost> _hadithOverlayPosts = const [];

  int _selectedVideoTab = 0;

  static const _exitConfirmDuration = Duration(seconds: 2);
  Timer? _exitResetTimer;
  bool _exitArmed = false;
  bool _isDrawerOpen = false;

  void _handleBackPress() {
    if (_exitArmed) {
      _exitResetTimer?.cancel();
      _exitArmed = false;
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      SystemNavigator.pop();
      return;
    }

    _exitArmed = true;
    _exitResetTimer?.cancel();
    _exitResetTimer = Timer(_exitConfirmDuration, () {
      _exitArmed = false;
    });

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('اضغط رجوع مرة أخرى للخروج من التطبيق'),
          duration: _exitConfirmDuration,
        ),
      );
  }

  @override
  void initState() {
    super.initState();
    _activeRepo = widget.repository;
    _loadHomeData();
  }

  @override
  void dispose() {
    _exitResetTimer?.cancel();
    super.dispose();
  }

  BlogCategory? _findCategory(List<BlogCategory> list, String keyword) {
    for (final cat in list) {
      if (cat.name.contains(keyword)) return cat;
    }
    return null;
  }

  Future<void> _loadHomeData() async {
    setState(() {
      _loading = true;
      _errorMessage = null;
    });

    try {
      final cats = await _activeRepo.fetchCategories();
      final latestFuture = _activeRepo.fetchPosts(perPage: 10);

      final dialogueCat = _findCategory(cats, 'الحوار السني الشيعي');
      final newsCat = _findCategory(cats, 'أخبار أهل السنة');
      final videoCat = _findCategory(cats, 'فيديو');
      final shiaRefutesCat = _findCategory(cats, 'رد الشيعة على الشيعة');
      final clarificationsCat = _findCategory(cats, 'شبهات وبيانها');
      final hadithCat = _findCategory(cats, 'علم الحديث عند الشيعة');

      final results = await Future.wait([
        latestFuture,
        if (dialogueCat != null)
          _activeRepo.fetchPosts(categoryId: dialogueCat.id, perPage: 4)
        else
          Future.value(
            const PagedPosts(
              posts: [],
              totalPages: 1,
              totalPosts: 0,
              currentPage: 1,
            ),
          ),
        if (newsCat != null)
          _activeRepo.fetchPosts(categoryId: newsCat.id, perPage: 4)
        else
          Future.value(
            const PagedPosts(
              posts: [],
              totalPages: 1,
              totalPosts: 0,
              currentPage: 1,
            ),
          ),
        if (videoCat != null)
          _activeRepo.fetchPosts(categoryId: videoCat.id, perPage: 3)
        else
          Future.value(
            const PagedPosts(
              posts: [],
              totalPages: 1,
              totalPosts: 0,
              currentPage: 1,
            ),
          ),
        if (shiaRefutesCat != null)
          _activeRepo.fetchPosts(categoryId: shiaRefutesCat.id, perPage: 3)
        else
          Future.value(
            const PagedPosts(
              posts: [],
              totalPages: 1,
              totalPosts: 0,
              currentPage: 1,
            ),
          ),
        if (clarificationsCat != null)
          _activeRepo.fetchPosts(categoryId: clarificationsCat.id, perPage: 3)
        else
          Future.value(
            const PagedPosts(
              posts: [],
              totalPages: 1,
              totalPosts: 0,
              currentPage: 1,
            ),
          ),
        if (hadithCat != null)
          _activeRepo.fetchPosts(categoryId: hadithCat.id, perPage: 6)
        else
          Future.value(
            const PagedPosts(
              posts: [],
              totalPages: 1,
              totalPosts: 0,
              currentPage: 1,
            ),
          ),
      ]);

      if (!mounted) return;
      final latestPosts = results[0].posts;
      setState(() {
        _categories = cats;
        _heroPosts = latestPosts.take(4).toList();
        _dialoguePosts = results[1].posts.isNotEmpty
            ? results[1].posts
            : latestPosts.take(2).toList();
        _newsPosts = results[2].posts.isNotEmpty
            ? results[2].posts
            : latestPosts.skip(2).take(2).toList();
        _videoTabPosts = results[3].posts;
        _shiaRefutesPosts = results[4].posts;
        _clarificationsPosts = results[5].posts;
        _hadithOverlayPosts = results[6].posts.isNotEmpty
            ? results[6].posts
            : latestPosts.take(4).toList();
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _errorMessage = e.toString();
      });
    }
  }

  void _enableSamplePreview() {
    _activeRepo = SampleBlogData();
    _usingSampleFallback = true;
    _loadHomeData();
  }

  void _openCategoryByKeyword(String keyword, String fallbackTitle) {
    final match = _findCategory(_categories, keyword);
    if (match == null) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CategoryArchiveScreen(
          repository: _activeRepo,
          categories: _categories,
          category: match,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _isDrawerOpen,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _handleBackPress();
      },
      child: BoxedPageScaffold(
        repository: _activeRepo,
        categories: _categories,
        onRefresh: _loadHomeData,
        onDrawerChanged: (isOpened) {
          if (_isDrawerOpen != isOpened) {
            setState(() => _isDrawerOpen = isOpened);
          }
        },
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // const MinbarPromoBanner(),
            if (_usingSampleFallback)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppPalette.of(context).goldAccent
                      .withValues(alpha: 0.16),
                  border: Border.all(color: AppPalette.of(context).goldAccent),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'وضع المعاينة المحلية (بيانات نموذجية من الموقع)',
                        style: AppTheme.metaStyle(
                          AppPalette.of(context),
                          fontSize: 12,
                          color: AppPalette.of(context).textPrimary,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        _activeRepo = widget.repository;
                        _usingSampleFallback = false;
                        _loadHomeData();
                      },
                      child: const Text('الاتصال بالموقع'),
                    ),
                  ],
                ),
              ),
            if (_loading)
              Padding(
                padding: EdgeInsets.symmetric(vertical: 80),
                child: Center(
                  child: CircularProgressIndicator(
                    color: AppPalette.of(context).accent,
                  ),
                ),
              )
            else if (_errorMessage != null)
              _ErrorStateBox(
                message: _errorMessage!,
                onRetry: _loadHomeData,
                onPreviewSample: _enableSamplePreview,
              )
            else
              _buildSections(context),
          ],
        ),
      ),
    );
  }

  Widget _buildSections(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 860;
    final allLoaded = [
      ..._heroPosts,
      ..._dialoguePosts,
      ..._newsPosts,
      ..._hadithOverlayPosts,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_heroPosts.isNotEmpty) ...[
          HeroSlider(
            posts: _heroPosts,
            onPostTap: (post) => openPostDetail(
              context,
              repository: _activeRepo,
              categories: _categories,
              post: post,
              siblingPosts: allLoaded,
            ),
          ),
          const SizedBox(height: 24),
        ],

        // 2-Column Showcase Row: الحوار السني الشيعي + أخبار أهل السنة في العالم
        if (isWide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _CategoryShowcaseBlock(
                  title: 'الحوار السني الشيعي',
                  posts: _dialoguePosts.take(2).toList(),
                  onViewAll: () => _openCategoryByKeyword(
                    'الحوار السني الشيعي',
                    'الحوار السني الشيعي',
                  ),
                  onPostTap: (p) => openPostDetail(
                    context,
                    repository: _activeRepo,
                    categories: _categories,
                    post: p,
                    siblingPosts: _dialoguePosts,
                  ),
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: _CategoryShowcaseBlock(
                  title: 'أخبار أهل السنة في العالم',
                  posts: _newsPosts.take(2).toList(),
                  onViewAll: () => _openCategoryByKeyword(
                    'أخبار أهل السنة',
                    'أخبار أهل السنة في العالم',
                  ),
                  onPostTap: (p) => openPostDetail(
                    context,
                    repository: _activeRepo,
                    categories: _categories,
                    post: p,
                    siblingPosts: _newsPosts,
                  ),
                ),
              ),
            ],
          )
        else ...[
          _CategoryShowcaseBlock(
            title: 'الحوار السني الشيعي',
            posts: _dialoguePosts.take(2).toList(),
            onViewAll: () => _openCategoryByKeyword(
              'الحوار السني الشيعي',
              'الحوار السني الشيعي',
            ),
            onPostTap: (p) => openPostDetail(
              context,
              repository: _activeRepo,
              categories: _categories,
              post: p,
              siblingPosts: _dialoguePosts,
            ),
          ),
          const SizedBox(height: 20),
          _CategoryShowcaseBlock(
            title: 'أخبار أهل السنة في العالم',
            posts: _newsPosts.take(2).toList(),
            onViewAll: () => _openCategoryByKeyword(
              'أخبار أهل السنة',
              'أخبار أهل السنة في العالم',
            ),
            onPostTap: (p) => openPostDetail(
              context,
              repository: _activeRepo,
              categories: _categories,
              post: p,
              siblingPosts: _newsPosts,
            ),
          ),
        ],

        const SizedBox(height: 24),

        // Interactive Tabbed Video Block: فيديو | رد الشيعة على الشيعة | شبهات وبيانها
        _buildTabbedVideoSection(context, isWide),

        const SizedBox(height: 24),

        // 3-Column Overlay Grid: علم الحديث عند الشيعة
        if (_hadithOverlayPosts.isNotEmpty) ...[
          SectionHeaderBar(
            title: 'علم الحديث عند الشيعة',
            onViewAll: () => _openCategoryByKeyword(
              'علم الحديث عند الشيعة',
              'علم الحديث عند الشيعة',
            ),
          ),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppPalette.of(context).cardWhite,
              border: Border.all(color: AppPalette.of(context).borderLight),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final cols = constraints.maxWidth >= 820
                    ? 3
                    : (constraints.maxWidth >= 520 ? 2 : 1);
                const spacing = 14.0;
                final itemWidth =
                    (constraints.maxWidth - spacing * (cols - 1)) / cols;
                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: [
                    for (final post in _hadithOverlayPosts.take(6))
                      SizedBox(
                        width: itemWidth,
                        child: OverlayPostCard(
                          post: post,
                          onTap: () => openPostDetail(
                            context,
                            repository: _activeRepo,
                            categories: _categories,
                            post: post,
                            siblingPosts: _hadithOverlayPosts,
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 24),
        ],

        // All Site Categories Quick Directory
        if (_categories.isNotEmpty) _buildCategoryDirectory(context),
      ],
    );
  }

  Widget _buildTabbedVideoSection(BuildContext context, bool isWide) {
    final tabTitles = const ['فيديو', 'رد الشيعة على الشيعة', 'شبهات وبيانها'];
    final tabPosts = [
      _videoTabPosts,
      _shiaRefutesPosts,
      _clarificationsPosts,
    ][_selectedVideoTab];

    return Container(
      decoration: BoxDecoration(
        color: AppPalette.of(context).cardWhite,
        border: Border.all(color: AppPalette.of(context).borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: AppPalette.of(context).primaryBrown,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(tabTitles.length, (i) {
                  final selected = i == _selectedVideoTab;
                  return InkWell(
                    onTap: () => setState(() => _selectedVideoTab = i),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: selected
                                ? AppPalette.of(context).goldAccent
                                : Colors.transparent,
                            width: 3,
                          ),
                        ),
                      ),
                      child: Text(
                        tabTitles[i],
                        style: AppTheme.headingStyle(
                          AppPalette.of(context),
                          fontSize: 14,
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: selected
                              ? Colors.white
                              : Colors.white.withValues(alpha: 0.8),
                          height: 1.2,
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: tabPosts.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: Text(
                        'لا توجد منشورات في هذا التبويب حالياً.',
                        style: AppTheme.metaStyle(
                          AppPalette.of(context),
                          fontSize: 13,
                        ),
                      ),
                    ),
                  )
                : LayoutBuilder(
                    builder: (context, constraints) {
                      final cols = constraints.maxWidth >= 780
                          ? 3
                          : (constraints.maxWidth >= 500 ? 2 : 1);
                      const spacing = 14.0;
                      final itemWidth =
                          (constraints.maxWidth - spacing * (cols - 1)) / cols;
                      return Wrap(
                        spacing: spacing,
                        runSpacing: spacing,
                        children: [
                          for (final post in tabPosts.take(3))
                            SizedBox(
                              width: itemWidth,
                              child: ClassicPostCard(
                                post: post,
                                showExcerpt: false,
                                onTap: () => openPostDetail(
                                  context,
                                  repository: _activeRepo,
                                  categories: _categories,
                                  post: post,
                                  siblingPosts: tabPosts,
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryDirectory(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeaderBar(title: 'تصفح جميع أقسام الموقع'),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppPalette.of(context).cardWhite,
            border: Border.all(color: AppPalette.of(context).borderLight),
          ),
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final cat in _categories)
                InkWell(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => CategoryArchiveScreen(
                          repository: _activeRepo,
                          categories: _categories,
                          category: cat,
                        ),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: AppPalette.of(context).surfaceIvory,
                      border: Border.all(
                        color: AppPalette.of(context).borderLight,
                      ),
                      borderRadius: BorderRadius.circular(2),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          cat.name,
                          style: AppTheme.headingStyle(
                            AppPalette.of(context),
                            fontSize: 13.5,
                            color: AppPalette.of(context).textPrimary,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          color: AppPalette.of(context).primaryBrown,
                          child: Text(
                            '${cat.count}',
                            style: AppTheme.metaStyle(
                              AppPalette.of(context),
                              fontSize: 11,
                              color: Colors.white,
                            ),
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

class _CategoryShowcaseBlock extends StatelessWidget {
  const _CategoryShowcaseBlock({
    required this.title,
    required this.posts,
    required this.onViewAll,
    required this.onPostTap,
  });

  final String title;
  final List<BlogPost> posts;
  final VoidCallback onViewAll;
  final ValueChanged<BlogPost> onPostTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppPalette.of(context).cardWhite,
        border: Border.all(color: AppPalette.of(context).borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeaderBar(title: title, onViewAll: onViewAll),
          Padding(
            padding: const EdgeInsets.all(14),
            child: posts.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Center(
                      child: Text(
                        'لا توجد مقالات متاحة حالياً.',
                        style: AppTheme.metaStyle(
                          AppPalette.of(context),
                          fontSize: 13,
                        ),
                      ),
                    ),
                  )
                : LayoutBuilder(
                    builder: (context, constraints) {
                      final twoCols =
                          constraints.maxWidth >= 430 && posts.length > 1;
                      if (!twoCols) {
                        return Column(
                          children: [
                            for (var i = 0; i < posts.length; i++) ...[
                              ClassicPostCard(
                                post: posts[i],
                                onTap: () => onPostTap(posts[i]),
                              ),
                              if (i < posts.length - 1)
                                const SizedBox(height: 16),
                            ],
                          ],
                        );
                      }
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: ClassicPostCard(
                              post: posts[0],
                              onTap: () => onPostTap(posts[0]),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: ClassicPostCard(
                              post: posts[1],
                              onTap: () => onPostTap(posts[1]),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _ErrorStateBox extends StatelessWidget {
  const _ErrorStateBox({
    required this.message,
    required this.onRetry,
    required this.onPreviewSample,
  });

  final String message;
  final VoidCallback onRetry;
  final VoidCallback onPreviewSample;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppPalette.of(context).cardWhite,
        border: Border.all(color: AppPalette.of(context).borderLight),
      ),
      child: Column(
        children: [
          Icon(Icons.wifi_off, size: 44, color: AppPalette.of(context).accent),
          const SizedBox(height: 12),
          Text(
            'تعذر الاتصال بموقع حوارات وإلزامات',
            style: AppTheme.headingStyle(AppPalette.of(context), fontSize: 17),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            message,
            style: AppTheme.metaStyle(AppPalette.of(context), fontSize: 13),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh, size: 18),
                label: const Text('إعادة المحاولة'),
              ),
              OutlinedButton.icon(
                onPressed: onPreviewSample,
                icon: const Icon(Icons.visibility_outlined, size: 18),
                label: const Text('عرض بيانات نموذجية'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
