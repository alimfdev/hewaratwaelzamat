import 'package:material_ui/material_ui.dart';

import '../models/blog_models.dart';
import '../services/wordpress_api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/boxed_page_scaffold.dart';
import '../widgets/post_cards.dart';
import '../widgets/site_chrome.dart';

/// Paginated archive screen for any WordPress category.
class CategoryArchiveScreen extends StatefulWidget {
  const CategoryArchiveScreen({
    super.key,
    required this.repository,
    required this.categories,
    required this.category,
  });

  final BlogRepository repository;
  final List<BlogCategory> categories;
  final BlogCategory category;

  @override
  State<CategoryArchiveScreen> createState() => _CategoryArchiveScreenState();
}

class _CategoryArchiveScreenState extends State<CategoryArchiveScreen> {
  bool _loading = true;
  String? _error;
  List<BlogPost> _posts = const [];
  int _currentPage = 1;
  int _totalPages = 1;

  @override
  void initState() {
    super.initState();
    _loadPage(1);
  }

  Future<void> _loadPage(int page) async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final result = await widget.repository.fetchPosts(
        categoryId: widget.category.id,
        page: page,
        perPage: 12,
      );
      if (!mounted) return;
      setState(() {
        _posts = result.posts;
        _currentPage = result.currentPage;
        _totalPages = result.totalPages;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BoxedPageScaffold(
      repository: widget.repository,
      categories: widget.categories,
      activeCategoryId: widget.category.id,
      onRefresh: () => _loadPage(_currentPage),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 6,
              children: [
                InkWell(
                  onTap: () => Navigator.of(context).popUntil((r) => r.isFirst),
                  child: Text(
                    'الصفحة الرئيسية',
                    style: AppTheme.metaStyle(
                      AppPalette.of(context),
                      fontSize: 12.5,
                      color: AppPalette.of(context).accent,
                    ),
                  ),
                ),
                Text(
                  '‹',
                  style: TextStyle(color: AppPalette.of(context).textMeta),
                ),
                Text(
                  widget.category.name,
                  style: AppTheme.metaStyle(
                    AppPalette.of(context),
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
          // const MinbarPromoBanner(),
          SectionHeaderBar(
            title: '${widget.category.name} (${widget.category.count})',
          ),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppPalette.of(context).cardWhite,
              border: Border.all(color: AppPalette.of(context).borderLight),
            ),
            child: _loading
                ? Padding(
                    padding: EdgeInsets.symmetric(vertical: 60),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppPalette.of(context).accent,
                      ),
                    ),
                  )
                : _error != null
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: Column(
                      children: [
                        Text(
                          _error!,
                          style: AppTheme.bodyStyle(
                            AppPalette.of(context),
                            fontSize: 14,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: () => _loadPage(_currentPage),
                          child: const Text('إعادة المحاولة'),
                        ),
                      ],
                    ),
                  )
                : _posts.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: Center(
                      child: Text(
                        'لا توجد مقالات في هذا القسم.',
                        style: AppTheme.bodyStyle(
                          AppPalette.of(context),
                          fontSize: 15,
                        ),
                      ),
                    ),
                  )
                : Column(
                    children: [
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final cols = constraints.maxWidth >= 820
                              ? 3
                              : (constraints.maxWidth >= 500 ? 2 : 1);
                          const spacing = 16.0;
                          final itemWidth =
                              (constraints.maxWidth - spacing * (cols - 1)) /
                              cols;
                          return Wrap(
                            spacing: spacing,
                            runSpacing: 20,
                            children: [
                              for (final post in _posts)
                                SizedBox(
                                  width: itemWidth,
                                  child: ClassicPostCard(
                                    post: post,
                                    onTap: () => openPostDetail(
                                      context,
                                      repository: widget.repository,
                                      categories: widget.categories,
                                      post: post,
                                      siblingPosts: _posts,
                                    ),
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                      if (_totalPages > 1) ...[
                        const SizedBox(height: 24),
                        _PaginationBar(
                          currentPage: _currentPage,
                          totalPages: _totalPages,
                          onPageSelected: _loadPage,
                        ),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _PaginationBar extends StatelessWidget {
  const _PaginationBar({
    required this.currentPage,
    required this.totalPages,
    required this.onPageSelected,
  });

  final int currentPage;
  final int totalPages;
  final ValueChanged<int> onPageSelected;

  @override
  Widget build(BuildContext context) {
    final pages = <int>{1, totalPages};
    for (var i = currentPage - 1; i <= currentPage + 1; i++) {
      if (i >= 1 && i <= totalPages) pages.add(i);
    }
    final sorted = pages.toList()..sort();

    return Wrap(
      spacing: 6,
      runSpacing: 6,
      alignment: WrapAlignment.center,
      children: [
        if (currentPage > 1)
          _PageButton(
            label: 'السابق',
            onTap: () => onPageSelected(currentPage - 1),
          ),
        for (var i = 0; i < sorted.length; i++) ...[
          if (i > 0 && sorted[i] - sorted[i - 1] > 1)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              child: Text(
                '...',
                style: TextStyle(color: AppPalette.of(context).textMeta),
              ),
            ),
          _PageButton(
            label: '${sorted[i]}',
            isActive: sorted[i] == currentPage,
            onTap: () => onPageSelected(sorted[i]),
          ),
        ],
        if (currentPage < totalPages)
          _PageButton(
            label: 'التالي',
            onTap: () => onPageSelected(currentPage + 1),
          ),
      ],
    );
  }
}

class _PageButton extends StatelessWidget {
  const _PageButton({
    required this.label,
    required this.onTap,
    this.isActive = false,
  });

  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: isActive ? null : onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: isActive
              ? AppPalette.of(context).primaryBrown
              : AppPalette.of(context).surfaceIvory,
          border: Border.all(
            color: isActive
                ? AppPalette.of(context).primaryBrown
                : AppPalette.of(context).borderLight,
          ),
        ),
        child: Text(
          label,
          style: AppTheme.metaStyle(
            AppPalette.of(context),
            fontSize: 12.5,
            color: isActive ? Colors.white : AppPalette.of(context).textPrimary,
          ),
        ),
      ),
    );
  }
}
