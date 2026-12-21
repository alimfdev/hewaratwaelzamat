import 'package:material_ui/material_ui.dart';

import '../models/blog_models.dart';
import '../screens/category_archive_screen.dart';
import '../screens/favorites_screen.dart';
import '../screens/info_screens.dart';
import '../screens/post_detail_screen.dart';
import '../screens/search_screen.dart';
import '../services/wordpress_api_service.dart';
import '../theme/app_theme.dart';
import 'site_chrome.dart';

/// Shared boxed page frame matching 7ewaratwelzamat.com's 1280px parchment-framed layout.
class BoxedPageScaffold extends StatefulWidget {
  const BoxedPageScaffold({
    super.key,
    required this.repository,
    required this.categories,
    required this.body,
    this.activeCategoryId,
    this.onRefresh,
    this.onDrawerChanged,
  });

  final BlogRepository repository;
  final List<BlogCategory> categories;
  final Widget body;
  final int? activeCategoryId;
  final Future<void> Function()? onRefresh;
  final DrawerCallback? onDrawerChanged;

  @override
  State<BoxedPageScaffold> createState() => _BoxedPageScaffoldState();
}

class _BoxedPageScaffoldState extends State<BoxedPageScaffold> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final ScrollController _scrollController = ScrollController();
  bool _showBackToTop = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final shouldShow =
        _scrollController.hasClients && _scrollController.offset > 300;
    if (shouldShow != _showBackToTop) {
      setState(() => _showBackToTop = shouldShow);
    }
  }

  void _scrollToTop() {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOut,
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
    final width = MediaQuery.sizeOf(context).width;
    final horizontalPad = width >= 900 ? 28.0 : 12.0;

    final content = SingleChildScrollView(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1280),
          child: Container(
            decoration: BoxDecoration(
              color: AppPalette.of(context).surfaceIvory,
              boxShadow: width >= 900
                  ? [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.22),
                        blurRadius: 6,
                      ),
                    ]
                  : null,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SiteNavBar(
                  categories: widget.categories,
                  activeCategoryId: widget.activeCategoryId,
                  onHomeTap: _navigateHome,
                  onAboutTap: _openAbout,
                  onContactTap: _openContact,
                  onCategoryTap: _openCategory,
                  onSearchTap: _openSearch,
                  onFavoritesTap: _openFavorites,
                  onDrawerTap: () => _scaffoldKey.currentState?.openDrawer(),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: horizontalPad,
                    vertical: 12,
                  ),
                  child: widget.body,
                ),
                const SiteFooter(),
              ],
            ),
          ),
        ),
      ),
    );

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppPalette.of(context).parchmentBg,
      onDrawerChanged: widget.onDrawerChanged,
      drawer: SiteDrawer(
        categories: widget.categories,
        onHomeTap: _navigateHome,
        onCategoryTap: _openCategory,
        onSearchTap: _openSearch,
        onFavoritesTap: _openFavorites,
        onAboutTap: _openAbout,
        onContactTap: _openContact,
      ),
      body: SafeArea(
        child: widget.onRefresh != null
            ? RefreshIndicator(
                color: AppPalette.of(context).accent,
                onRefresh: widget.onRefresh!,
                child: content,
              )
            : content,
      ),
      floatingActionButton: _showBackToTop
          ? SizedBox(
              width: 40,
              height: 40,
              child: FloatingActionButton(
                heroTag: null,
                onPressed: _scrollToTop,
                backgroundColor: AppPalette.of(context).primaryBrown,
                foregroundColor: Colors.white,
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(2),
                ),
                child: const Icon(Icons.arrow_upward, size: 20),
              ),
            )
          : null,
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
