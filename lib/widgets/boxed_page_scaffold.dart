import 'package:material_ui/material_ui.dart';

import '../models/blog_models.dart';
import '../screens/category_archive_screen.dart';
import '../screens/favorites_screen.dart';
import '../screens/info_screens.dart';
import '../screens/post_detail_screen.dart';
import '../screens/search_screen.dart';
import '../services/wordpress_api_service.dart';
import '../theme/app_theme.dart';
import 'app_bottom_navigation_bar.dart';
import 'site_chrome.dart';

/// Shared modern app shell matching HomeScreen with a floating SliverAppBar,
/// smooth bouncing scroll physics, drawer navigation, and compact footer.
class BoxedPageScaffold extends StatefulWidget {
  const BoxedPageScaffold({
    super.key,
    required this.repository,
    required this.categories,
    this.body,
    this.bodySlivers,
    this.enableSelectionArea = false,
    this.title,
    this.activeCategoryId,
    this.onRefresh,
    this.onDrawerChanged,
    this.maxContentWidth = 1180,
    this.showSearchAction = true,
    this.showFavoritesAction = true,
    this.extraActions = const [],
  }) : assert(body != null || bodySlivers != null);

  final BlogRepository repository;
  final List<BlogCategory> categories;
  final Widget? body;
  final List<Widget>? bodySlivers;
  final bool enableSelectionArea;
  final String? title;
  final int? activeCategoryId;
  final Future<void> Function()? onRefresh;
  final DrawerCallback? onDrawerChanged;
  final double maxContentWidth;
  final bool showSearchAction;
  final bool showFavoritesAction;
  final List<Widget> extraActions;

  @override
  State<BoxedPageScaffold> createState() => _BoxedPageScaffoldState();
}

class _BoxedPageScaffoldState extends State<BoxedPageScaffold> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<bool> _showBackToTopNotifier = ValueNotifier<bool>(false);
  bool _isDrawerOpen = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _showBackToTopNotifier.dispose();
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

  void _navigateHome() {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  void _openCategory(BlogCategory category) {
    if (widget.activeCategoryId == category.id) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CategoryArchiveScreen(
          repository: widget.repository,
          categories: widget.categories,
          category: category,
        ),
      ),
    );
  }

  void _openSearch() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SearchScreen(
          repository: widget.repository,
          categories: widget.categories,
        ),
      ),
    );
  }

  void _openFavorites() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => FavoritesScreen(
          repository: widget.repository,
          categories: widget.categories,
        ),
      ),
    );
  }

  void _openAbout() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AboutScreen(
          repository: widget.repository,
          categories: widget.categories,
        ),
      ),
    );
  }

  void _openContact() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ContactScreen(
          repository: widget.repository,
          categories: widget.categories,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 880;
    final horizontalPad = isWide ? 24.0 : 14.0;
    final canPop =
        ModalRoute.of(context)?.canPop ?? Navigator.of(context).canPop();

    final scrollView = CustomScrollView(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      slivers: [
        SliverAppBar(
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
          leading: canPop
              ? IconButton(
                  tooltip: 'رجوع',
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(
                    Icons.arrow_back_rounded,
                    color: Colors.white,
                  ),
                )
              : IconButton(
                  tooltip: 'القائمة',
                  onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                  icon: const Icon(Icons.menu, color: Colors.white),
                ),
          titleSpacing: 4,
          title: Text(
            widget.title ?? 'حوارات وإلزامات',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTheme.headingStyle(
              palette,
              fontSize: 16.5,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              height: 1.2,
            ),
          ),
          actions: [
            ...widget.extraActions,
            if (widget.showFavoritesAction)
              IconButton(
                tooltip: 'المفضلة',
                onPressed: _openFavorites,
                icon: const Icon(
                  Icons.bookmark_outline_rounded,
                  color: Colors.white,
                ),
              ),
            if (widget.showSearchAction)
              IconButton(
                tooltip: 'بحث',
                onPressed: _openSearch,
                icon: const Icon(Icons.search_rounded, color: Colors.white),
              ),
            const AppearanceToggleButton(),
            // if (canPop)
            //   IconButton(
            //     tooltip: 'رجوع',
            //     onPressed: () => Navigator.of(context).maybePop(),
            //     icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
            //   ),
            // const SizedBox(width: 2),
          ],
        ),
        if (widget.bodySlivers != null) ...[
          const SliverToBoxAdapter(child: SizedBox(height: 16)),
          for (final sliver in widget.bodySlivers!)
            SliverPadding(
              padding: EdgeInsets.symmetric(
                horizontal: ((width - widget.maxContentWidth) / 2).clamp(
                  horizontalPad,
                  double.infinity,
                ),
              ),
              sliver: sliver,
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 28)),
        ] else
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: widget.maxContentWidth),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    horizontalPad,
                    16,
                    horizontalPad,
                    28,
                  ),
                  child: widget.body,
                ),
              ),
            ),
          ),
        const SliverFillRemaining(
          hasScrollBody: false,
          child: Align(alignment: Alignment.bottomCenter, child: SiteFooter()),
        ),
      ],
    );

    final bodyContent = widget.enableSelectionArea
        ? SelectionArea(child: scrollView)
        : scrollView;

    return ColoredBox(
      color: palette.surfaceIvory,
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: Colors.transparent,
        onDrawerChanged: (isOpened) {
          if (_isDrawerOpen != isOpened) {
            setState(() => _isDrawerOpen = isOpened);
          }
          widget.onDrawerChanged?.call(isOpened);
        },
        drawer: SiteDrawer(
          categories: widget.categories,
          onHomeTap: _navigateHome,
          onCategoryTap: _openCategory,
          onSearchTap: _openSearch,
          onFavoritesTap: _openFavorites,
          onAboutTap: _openAbout,
          onContactTap: _openContact,
        ),
        body: DrawerStateScope(
          isDrawerOpen: _isDrawerOpen,
          child: widget.onRefresh != null
              ? RefreshIndicator(
                  color: palette.accent,
                  backgroundColor: palette.cardWhite,
                  onRefresh: widget.onRefresh!,
                  child: bodyContent,
                )
              : bodyContent,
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
          canPop: canPop,
          onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
          onHomeTap: _navigateHome,
          onSearchTap: widget.showSearchAction ? _openSearch : null,
          onFavoritesTap: widget.showFavoritesAction ? _openFavorites : null,
          onBackTap: () => Navigator.of(context).maybePop(),
        ),
      ),
    );
  }
}

/// Helper to navigate cleanly to [PostDetailScreen].
void openPostDetail(
  BuildContext context, {
  required BlogRepository repository,
  required List<BlogCategory> categories,
  required BlogPost post,
  List<BlogPost> siblingPosts = const [],
}) {
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => PostDetailScreen(
        repository: repository,
        categories: categories,
        post: post,
        siblingPosts: siblingPosts,
      ),
    ),
  );
}
