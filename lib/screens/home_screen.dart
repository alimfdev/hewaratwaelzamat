import 'dart:async';

import 'package:flutter/services.dart';
import 'package:hewarat_welzamat/widgets/app_bottom_navigation_bar.dart';
import 'package:material_ui/material_ui.dart';

import '../models/blog_models.dart';
import '../services/wordpress_api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/boxed_page_scaffold.dart';
import '../widgets/home_modern_widgets.dart';
import '../widgets/site_chrome.dart';
import 'category_archive_screen.dart';
import 'favorites_screen.dart';
import 'info_screens.dart';
import 'search_screen.dart';
import '../utils/home_data_cache.dart';

/// Modern editorial homepage for 7ewaratwelzamat.com with smooth progressive loading,
/// floating app bar, peeking carousels, and full light/dark mode support.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.repository});

  final BlogRepository repository;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<bool> _showBackToTopNotifier = ValueNotifier<bool>(false);
  late final AnimationController _sectionsRevealController;
  bool _hasStartedSectionsReveal = false;

  late BlogRepository _activeRepo;
  bool _loading = true;
  bool _sectionsLoading = false;
  String? _errorMessage;
  bool _usingSampleFallback = false;
  int _loadGeneration = 0;

  List<BlogCategory> _categories = const [];
  List<BlogPost> _heroPosts = const [];
  List<BlogPost> _latestPosts = const [];
  List<BlogPost> _dialoguePosts = const [];
  List<BlogPost> _newsPosts = const [];
  List<BlogPost> _videoTabPosts = const [];
  List<BlogPost> _shiaRefutesPosts = const [];
  List<BlogPost> _clarificationsPosts = const [];
  List<BlogPost> _hadithOverlayPosts = const [];

  final ValueNotifier<int> _selectedVideoTabNotifier = ValueNotifier<int>(0);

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
    _sectionsRevealController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _activeRepo = widget.repository;
    _scrollController.addListener(_onScroll);
    _loadCacheThenFetchData();
  }

  Future<void> _loadCacheThenFetchData() async {
    final cachedPosts = await HomeDataCache.getCachedPosts();
    final cachedCats = await HomeDataCache.getCachedCategories();

    if (mounted && cachedPosts != null && cachedPosts.isNotEmpty) {
      setState(() {
        _latestPosts = cachedPosts;
        _heroPosts = cachedPosts.take(5).toList();
        if (_dialoguePosts.isEmpty) {
          _dialoguePosts = cachedPosts.take(3).toList();
        }
        if (_newsPosts.isEmpty) {
          _newsPosts = cachedPosts.skip(3).take(3).toList();
        }
        if (_hadithOverlayPosts.isEmpty) {
          _hadithOverlayPosts = cachedPosts.take(4).toList();
        }
        if (cachedCats != null && cachedCats.isNotEmpty) {
          _categories = cachedCats;
        }
        _loading = false;
      });
    }

    _loadHomeData();
  }

  @override
  void dispose() {
    _sectionsRevealController.dispose();
    _showBackToTopNotifier.dispose();
    _selectedVideoTabNotifier.dispose();
    _exitResetTimer?.cancel();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final shouldShow =
        _scrollController.hasClients && _scrollController.offset > 360;
    if (shouldShow != _showBackToTopNotifier.value) {
      _showBackToTopNotifier.value = shouldShow;
    }
  }

  void _scrollToTop() {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
    );
  }

  BlogCategory? _findCategory(List<BlogCategory> list, String keyword) {
    for (final cat in list) {
      if (cat.name.contains(keyword)) return cat;
    }
    return null;
  }

  Future<void> _loadHomeData() async {
    final generation = ++_loadGeneration;
    final hasCachedContent = _heroPosts.isNotEmpty || _categories.isNotEmpty;

    setState(() {
      if (!hasCachedContent) _loading = true;
      _sectionsLoading = true;
      _errorMessage = null;
    });

    final repo = _activeRepo;
    Object? latestError;
    Object? categoriesError;

    // Fetch latest posts and categories in parallel so the hero renders immediately.
    final latestFuture = repo
        .fetchPosts(perPage: 10)
        .then<PagedPosts?>((value) => value)
        .catchError((Object e) {
          latestError = e;
          return null;
        });

    final categoriesFuture = repo
        .fetchCategories()
        .then<List<BlogCategory>?>((value) => value)
        .catchError((Object e) {
          categoriesError = e;
          return null;
        });

    final latestResult = await latestFuture;
    if (!mounted || generation != _loadGeneration) return;

    if (latestResult != null) {
      final latestPosts = latestResult.posts;
      setState(() {
        _latestPosts = latestPosts;
        _heroPosts = latestPosts.take(5).toList();
        if (_dialoguePosts.isEmpty) {
          _dialoguePosts = latestPosts.take(3).toList();
        }
        if (_newsPosts.isEmpty) {
          _newsPosts = latestPosts.skip(3).take(3).toList();
        }
        if (_hadithOverlayPosts.isEmpty) {
          _hadithOverlayPosts = latestPosts.take(4).toList();
        }
        _loading = false;
        _errorMessage = null;
      });
    }

    final cats = await categoriesFuture;
    if (!mounted || generation != _loadGeneration) return;

    if (cats == null && latestResult == null) {
      setState(() {
        _loading = false;
        _sectionsLoading = false;
        if (!hasCachedContent) {
          _errorMessage = (latestError ?? categoriesError).toString();
        }
      });
      return;
    }

    if (cats != null) {
      if (latestResult != null) {
        HomeDataCache.saveCache(posts: latestResult.posts, categories: cats);
      }
      setState(() {
        _categories = cats;
        _loading = false;
      });

      final dialogueCat = _findCategory(cats, 'الحوار السني الشيعي');
      final newsCat = _findCategory(cats, 'أخبار أهل السنة');
      final videoCat = _findCategory(cats, 'فيديو');
      final shiaRefutesCat = _findCategory(cats, 'رد الشيعة على الشيعة');
      final clarificationsCat = _findCategory(cats, 'شبهات وبيانها');
      final hadithCat = _findCategory(cats, 'علم الحديث عند الشيعة');

      Future<PagedPosts?> fetchCat(BlogCategory? cat, int perPage) {
        if (cat == null) return Future.value(null);
        return runSafely(repo.fetchPosts(categoryId: cat.id, perPage: perPage));
      }

      final sectionResults = await Future.wait([
        fetchCat(dialogueCat, 4),
        fetchCat(newsCat, 4),
        fetchCat(videoCat, 4),
        fetchCat(shiaRefutesCat, 4),
        fetchCat(clarificationsCat, 4),
        fetchCat(hadithCat, 6),
      ]);

      if (!mounted || generation != _loadGeneration) return;

      setState(() {
        final fallbackLatest = _latestPosts;
        final dialoguePosts = sectionResults[0]?.posts;
        final newsPosts = sectionResults[1]?.posts;
        final videoPosts = sectionResults[2]?.posts;
        final shiaRefutesPosts = sectionResults[3]?.posts;
        final clarificationsPosts = sectionResults[4]?.posts;
        final hadithPosts = sectionResults[5]?.posts;

        if (dialoguePosts != null && dialoguePosts.isNotEmpty) {
          _dialoguePosts = dialoguePosts;
        } else if (fallbackLatest.isNotEmpty) {
          _dialoguePosts = fallbackLatest.take(3).toList();
        }

        if (newsPosts != null && newsPosts.isNotEmpty) {
          _newsPosts = newsPosts;
        } else if (fallbackLatest.length > 3) {
          _newsPosts = fallbackLatest.skip(3).take(3).toList();
        }

        if (videoPosts != null) _videoTabPosts = videoPosts;
        if (shiaRefutesPosts != null) _shiaRefutesPosts = shiaRefutesPosts;
        if (clarificationsPosts != null) {
          _clarificationsPosts = clarificationsPosts;
        }

        if (hadithPosts != null && hadithPosts.isNotEmpty) {
          _hadithOverlayPosts = hadithPosts;
        } else if (fallbackLatest.isNotEmpty) {
          _hadithOverlayPosts = fallbackLatest.take(4).toList();
        }

        _loading = false;
        _sectionsLoading = false;
      });
    } else {
      setState(() {
        _loading = false;
        _sectionsLoading = false;
      });
    }
  }

  void _enableSamplePreview() {
    _activeRepo = SampleBlogData();
    _usingSampleFallback = true;
    _heroPosts = const [];
    _categories = const [];
    _loadHomeData();
  }

  void _openCategory(BlogCategory category) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CategoryArchiveScreen(
          repository: _activeRepo,
          categories: _categories,
          category: category,
        ),
      ),
    );
  }

  void _openCategoryByKeyword(String keyword) {
    final match = _findCategory(_categories, keyword);
    if (match == null) return;
    _openCategory(match);
  }

  void _openSearch() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            SearchScreen(repository: _activeRepo, categories: _categories),
      ),
    );
  }

  void _openFavorites() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            FavoritesScreen(repository: _activeRepo, categories: _categories),
      ),
    );
  }

  void _openAbout() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            AboutScreen(repository: _activeRepo, categories: _categories),
      ),
    );
  }

  void _openContact() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            ContactScreen(repository: _activeRepo, categories: _categories),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 880;
    final horizontalPad = isWide ? 24.0 : 14.0;

    return PopScope(
      canPop: _isDrawerOpen,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _handleBackPress();
      },
      child: ColoredBox(
        color: palette.surfaceIvory,
        child: Scaffold(
          key: _scaffoldKey,
          backgroundColor: Colors.transparent,
          onDrawerChanged: (isOpened) {
            if (_isDrawerOpen != isOpened) {
              setState(() => _isDrawerOpen = isOpened);
            }
          },
          drawer: SiteDrawer(
            categories: _categories,
            onHomeTap: _scrollToTop,
            onCategoryTap: _openCategory,
            onSearchTap: _openSearch,
            onFavoritesTap: _openFavorites,
            onAboutTap: _openAbout,
            onContactTap: _openContact,
          ),
          body: DrawerStateScope(
            isDrawerOpen: _isDrawerOpen,
            child: RefreshIndicator(
              color: palette.accent,
              backgroundColor: palette.cardWhite,
              onRefresh: _loadHomeData,
              child: CustomScrollView(
                controller: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                slivers: [
                  _buildFloatingAppBar(context, palette, isWide),
                  if (_sectionsLoading && !_loading)
                    const SliverToBoxAdapter(
                      child: LinearProgressIndicator(
                        minHeight: 2,
                        backgroundColor: Colors.transparent,
                      ),
                    ),
                  SliverToBoxAdapter(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1180),
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                            horizontalPad,
                            14,
                            horizontalPad,
                            24,
                          ),
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 280),
                            switchInCurve: Curves.easeOutCubic,
                            switchOutCurve: Curves.easeIn,
                            child: _buildBodyState(context, palette, isWide),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SliverToBoxAdapter(child: SiteFooter()),
                ],
              ),
            ),
          ),
          floatingActionButton: ValueListenableBuilder<bool>(
            valueListenable: _showBackToTopNotifier,
            builder: (context, showBackToTop, child) {
              return showBackToTop
                  ? FloatingActionButton.small(
                      heroTag: null,
                      onPressed: _scrollToTop,
                      backgroundColor: palette.primaryBrown,
                      foregroundColor: Colors.white,
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.keyboard_arrow_up_rounded,
                        size: 22,
                      ),
                    )
                  : const SizedBox.shrink();
            },
          ),
          bottomNavigationBar: AppBottomNavigationBar(
            canPop: false,
            selectedIndex: 0,
            onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
            onHomeTap: _scrollToTop,
            onSearchTap: _openSearch,
            onFavoritesTap: _openFavorites,
          ),
        ),
      ),
    );
  }

  SliverAppBar _buildFloatingAppBar(
    BuildContext context,
    AppPalette palette,
    bool isWide,
  ) {
    return SliverAppBar(
      floating: true,
      snap: true,
      elevation: 0,
      scrolledUnderElevation: 2,
      backgroundColor: palette.navBrown,
      foregroundColor: Colors.white,
      toolbarHeight: 58,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1.5),
        child: Container(
          height: 1.5,
          color: palette.goldAccent.withValues(alpha: 0.45),
        ),
      ),
      leading: IconButton(
        tooltip: 'القائمة',
        onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        icon: const Icon(Icons.menu, color: Colors.white),
      ),
      titleSpacing: 4,
      title: InkWell(
        onTap: _scrollToTop,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.network(
                kSiteLogoUrl,
                height: 34,
                cacheHeight: 100,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => Icon(
                  Icons.auto_stories_rounded,
                  color: palette.goldAccent,
                  size: 24,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'الصفحة الرئيسية',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.headingStyle(
                        palette,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        height: 1.15,
                      ),
                    ),
                    if (isWide)
                      Text(
                        'أبحاث • وثائق • حوارات',
                        style: AppTheme.metaStyle(
                          palette,
                          fontSize: 10.5,
                          color: palette.goldAccent.withValues(alpha: 0.92),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        IconButton(
          tooltip: 'المفضلة',
          onPressed: _openFavorites,
          icon: const Icon(Icons.bookmark_outline_rounded, color: Colors.white),
        ),
        IconButton(
          tooltip: 'بحث',
          onPressed: _openSearch,
          icon: const Icon(Icons.search_rounded, color: Colors.white),
        ),
        const AppearanceToggleButton(),
        const SizedBox(width: 2),
      ],
    );
  }

  Widget _buildBodyState(
    BuildContext context,
    AppPalette palette,
    bool isWide,
  ) {
    if (_loading) {
      return const HomeLoadingSkeleton(key: ValueKey('skeleton'));
    }

    if (_errorMessage != null) {
      return _ErrorStateBox(
        key: const ValueKey('error'),
        message: _errorMessage!,
        onRetry: _loadHomeData,
        onPreviewSample: _enableSamplePreview,
      );
    }

    if (!_hasStartedSectionsReveal) {
      _hasStartedSectionsReveal = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _sectionsRevealController.forward();
      });
    }

    return Column(
      key: const ValueKey('content'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_usingSampleFallback) _buildSampleBanner(palette),
        _buildSections(context, palette, isWide),
      ],
    );
  }

  Widget _buildSampleBanner(AppPalette palette) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: palette.goldAccent.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: palette.goldAccent.withValues(alpha: 0.6)),
      ),
      child: Row(
        children: [
          Icon(Icons.offline_bolt_rounded, size: 18, color: palette.amberText),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'وضع المعاينة المحلية (بيانات نموذجية)',
              style: AppTheme.metaStyle(
                palette,
                fontSize: 12,
                color: palette.textPrimary,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              _activeRepo = widget.repository;
              _usingSampleFallback = false;
              _heroPosts = const [];
              _categories = const [];
              _loadHomeData();
            },
            style: TextButton.styleFrom(
              foregroundColor: palette.accent,
              visualDensity: VisualDensity.compact,
            ),
            child: const Text('الاتصال بالموقع'),
          ),
        ],
      ),
    );
  }

  Widget _buildSections(BuildContext context, AppPalette palette, bool isWide) {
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
          SmoothSectionReveal(
            progress: _sectionsRevealController,
            child: HomeHeroCarousel(
              posts: _heroPosts,
              onPostTap: (post) => openPostDetail(
                context,
                repository: _activeRepo,
                categories: _categories,
                post: post,
                siblingPosts: allLoaded,
              ),
            ),
          ),
          const SizedBox(height: 18),
        ],

        // Quick horizontal category chips for instant browsing
        if (_categories.isNotEmpty) ...[
          SmoothSectionReveal(
            delayMs: 50,
            progress: _sectionsRevealController,
            child: HomeCategoryChipStrip(
              categories: _categories.take(12).toList(),
              onCategoryTap: _openCategory,
            ),
          ),
          const SizedBox(height: 24),
        ],

        // Dialogue & News showcase
        if (isWide)
          SmoothSectionReveal(
            delayMs: 90,
            progress: _sectionsRevealController,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _EditorialShowcaseSection(
                    title: 'الحوار السني الشيعي',
                    posts: _dialoguePosts.take(3).toList(),
                    onViewAll: () =>
                        _openCategoryByKeyword('الحوار السني الشيعي'),
                    onPostTap: (p) => openPostDetail(
                      context,
                      repository: _activeRepo,
                      categories: _categories,
                      post: p,
                      siblingPosts: _dialoguePosts,
                    ),
                  ),
                ),
                const SizedBox(width: 22),
                Expanded(
                  child: _EditorialShowcaseSection(
                    title: 'أخبار أهل السنة في العالم',
                    posts: _newsPosts.take(3).toList(),
                    onViewAll: () => _openCategoryByKeyword('أخبار أهل السنة'),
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
            ),
          )
        else ...[
          SmoothSectionReveal(
            delayMs: 80,
            progress: _sectionsRevealController,
            child: _EditorialShowcaseSection(
              title: 'الحوار السني الشيعي',
              posts: _dialoguePosts.take(3).toList(),
              onViewAll: () => _openCategoryByKeyword('الحوار السني الشيعي'),
              onPostTap: (p) => openPostDetail(
                context,
                repository: _activeRepo,
                categories: _categories,
                post: p,
                siblingPosts: _dialoguePosts,
              ),
            ),
          ),
          const SizedBox(height: 26),
          SmoothSectionReveal(
            delayMs: 120,
            progress: _sectionsRevealController,
            child: _EditorialShowcaseSection(
              title: 'أخبار أهل السنة في العالم',
              posts: _newsPosts.take(3).toList(),
              compactOnly: true,
              onViewAll: () => _openCategoryByKeyword('أخبار أهل السنة'),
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

        const SizedBox(height: 28),

        // Interactive modern segmented video & refutations section
        SmoothSectionReveal(
          delayMs: 140,
          progress: _sectionsRevealController,
          child: _buildModernTabbedSection(context, palette, isWide),
        ),

        const SizedBox(height: 28),

        // Hadith studies showcase (horizontal carousel on phone, 3-col grid on wide)
        if (_hadithOverlayPosts.isNotEmpty) ...[
          SmoothSectionReveal(
            delayMs: 160,
            progress: _sectionsRevealController,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                HomeSectionHeader(
                  title: 'علم الحديث عند الشيعة',
                  subtitle: 'دراسات وتحقيقات مختارة',
                  onViewAll: () =>
                      _openCategoryByKeyword('علم الحديث عند الشيعة'),
                ),
                const SizedBox(height: 14),
                if (isWide)
                  LayoutBuilder(
                    builder: (context, constraints) {
                      const cols = 3;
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
                              child: ModernOverlayCard(
                                post: post,
                                height: 265,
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
                  )
                else
                  SizedBox(
                    height: 248,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      itemCount: _hadithOverlayPosts.take(6).length,
                      separatorBuilder: (_, _) => const SizedBox(width: 12),
                      itemBuilder: (context, i) {
                        final post = _hadithOverlayPosts[i];
                        return SizedBox(
                          width: 224,
                          child: ModernOverlayCard(
                            post: post,
                            height: 248,
                            onTap: () => openPostDetail(
                              context,
                              repository: _activeRepo,
                              categories: _categories,
                              post: post,
                              siblingPosts: _hadithOverlayPosts,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 28),
        ],

        // Browse all categories directory
        if (_categories.isNotEmpty)
          SmoothSectionReveal(
            delayMs: 180,
            progress: _sectionsRevealController,
            child: _buildCategoryDirectory(context, palette),
          ),
      ],
    );
  }

  Widget _buildModernTabbedSection(
    BuildContext context,
    AppPalette palette,
    bool isWide,
  ) {
    final tabTitles = const ['فيديو', 'رد الشيعة على الشيعة', 'شبهات وبيانها'];
    final allTabPosts = [
      _videoTabPosts,
      _shiaRefutesPosts,
      _clarificationsPosts,
    ];

    return ValueListenableBuilder<int>(
      valueListenable: _selectedVideoTabNotifier,
      builder: (context, selectedVideoTab, _) {
        final tabPosts = allTabPosts[selectedVideoTab];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const HomeSectionHeader(
              title: 'مختارات مرئية وعلمية',
              // subtitle: 'تنقل بسرعة بين أهم السلاسل',
            ),
            const SizedBox(height: 12),
            // Segmented pill tabs
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: palette.isDark
                    ? const Color(0xFF231D17)
                    : const Color(0xFFEEE8DC),
                borderRadius: BorderRadius.circular(14),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: List.generate(tabTitles.length, (i) {
                    final selected = i == selectedVideoTab;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: GestureDetector(
                        onTap: () {
                          if (_selectedVideoTabNotifier.value != i) {
                            _selectedVideoTabNotifier.value = i;
                          }
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 9,
                          ),
                          decoration: BoxDecoration(
                            color: selected
                                ? palette.primaryBrown
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: selected && !palette.isDark
                                ? [
                                    BoxShadow(
                                      color: palette.primaryBrown.withValues(
                                        alpha: 0.25,
                                      ),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ]
                                : null,
                          ),
                          child: Text(
                            tabTitles[i],
                            style: AppTheme.headingStyle(
                              palette,
                              fontSize: 13,
                              fontWeight: selected
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                              color: selected
                                  ? Colors.white
                                  : palette.textSecondaryOrPrimary,
                              height: 1.15,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
            const SizedBox(height: 14),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeIn,
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.04),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              ),
              child: KeyedSubtree(
                key: ValueKey(selectedVideoTab),
                child: tabPosts.isEmpty
                    ? Container(
                        padding: const EdgeInsets.symmetric(vertical: 28),
                        decoration: modernCardDecoration(
                          palette,
                          radius: 16,
                          elevated: false,
                        ),
                        child: Center(
                          child: Text(
                            'لا توجد منشورات في هذا التبويب حالياً.',
                            style: AppTheme.metaStyle(palette, fontSize: 13),
                          ),
                        ),
                      )
                    : isWide
                    ? LayoutBuilder(
                        builder: (context, constraints) {
                          const cols = 3;
                          const spacing = 14.0;
                          final itemWidth =
                              (constraints.maxWidth - spacing * (cols - 1)) /
                              cols;
                          return Wrap(
                            spacing: spacing,
                            runSpacing: spacing,
                            children: [
                              for (final post in tabPosts.take(3))
                                SizedBox(
                                  width: itemWidth,
                                  child: ModernStoryCard(
                                    post: post,
                                    showExcerpt: false,
                                    imageHeight: 160,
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
                      )
                    : SizedBox(
                        height: 274,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          itemCount: tabPosts.take(4).length,
                          separatorBuilder: (_, _) => const SizedBox(width: 12),
                          itemBuilder: (context, i) {
                            final post = tabPosts[i];
                            return SizedBox(
                              width: 264,
                              child: ModernStoryCard(
                                post: post,
                                showExcerpt: false,
                                imageHeight: 144,
                                onTap: () => openPostDetail(
                                  context,
                                  repository: _activeRepo,
                                  categories: _categories,
                                  post: post,
                                  siblingPosts: tabPosts,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildCategoryDirectory(BuildContext context, AppPalette palette) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const HomeSectionHeader(title: 'تصفح جميع أقسام الموقع'),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: modernCardDecoration(
            palette,
            radius: 16,
            elevated: false,
          ),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final cat in _categories)
                Material(
                  animationDuration: Duration.zero,
                  color: palette.surfaceIvory,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide(color: palette.borderLight),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => _openCategory(cat),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 8,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              cat.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTheme.headingStyle(
                                palette,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: palette.textPrimary,
                                height: 1.15,
                              ),
                            ),
                          ),
                          const SizedBox(width: 7),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: palette.primaryBrown,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${cat.count}',
                              style: AppTheme.metaStyle(
                                palette,
                                fontSize: 10.5,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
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

extension on AppPalette {
  Color get textSecondaryOrPrimary =>
      isDark ? textExcerpt : textPrimary.withValues(alpha: 0.8);
}

class _EditorialShowcaseSection extends StatelessWidget {
  const _EditorialShowcaseSection({
    required this.title,
    required this.posts,
    required this.onViewAll,
    required this.onPostTap,
    this.compactOnly = false,
  });

  final String title;
  final List<BlogPost> posts;
  final VoidCallback onViewAll;
  final ValueChanged<BlogPost> onPostTap;
  final bool compactOnly;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HomeSectionHeader(title: title, onViewAll: onViewAll),
        const SizedBox(height: 12),
        if (posts.isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 24),
            decoration: modernCardDecoration(
              palette,
              radius: 14,
              elevated: false,
            ),
            child: Center(
              child: Text(
                'لا توجد مقالات متاحة حالياً.',
                style: AppTheme.metaStyle(palette, fontSize: 13),
              ),
            ),
          )
        else ...[
          if (!compactOnly) ...[
            ModernStoryCard(
              post: posts.first,
              onTap: () => onPostTap(posts.first),
              imageHeight: 185,
            ),
            if (posts.length > 1) const SizedBox(height: 10),
          ],
          for (var i = (compactOnly ? 0 : 1); i < posts.length; i++) ...[
            EditorialListCard(post: posts[i], onTap: () => onPostTap(posts[i])),
            if (i < posts.length - 1) const SizedBox(height: 10),
          ],
        ],
      ],
    );
  }
}

class _ErrorStateBox extends StatelessWidget {
  const _ErrorStateBox({
    super.key,
    required this.message,
    required this.onRetry,
    required this.onPreviewSample,
  });

  final String message;
  final VoidCallback onRetry;
  final VoidCallback onPreviewSample;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 28),
      padding: const EdgeInsets.all(24),
      decoration: modernCardDecoration(palette, radius: 18),
      child: Column(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: palette.accent.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.wifi_off_rounded,
              size: 28,
              color: palette.accent,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'تعذر الاتصال بموقع حوارات وإلزامات',
            style: AppTheme.headingStyle(palette, fontSize: 17),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            message,
            style: AppTheme.metaStyle(palette, fontSize: 13),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              ElevatedButton.icon(
                onPressed: onRetry,
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('إعادة المحاولة'),
              ),
              OutlinedButton.icon(
                onPressed: onPreviewSample,
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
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
