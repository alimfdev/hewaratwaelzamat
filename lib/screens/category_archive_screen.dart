import 'package:material_ui/material_ui.dart';

import '../models/blog_models.dart';
import '../services/wordpress_api_service.dart';
import '../theme/app_theme.dart';
import '../utils/html_content_parser.dart';
import '../widgets/boxed_page_scaffold.dart';
import '../widgets/home_modern_widgets.dart';

/// Modern paginated archive screen for any WordPress category.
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
    final palette = AppPalette.of(context);
    final subtitle = widget.category.count > 0
        ? '${HtmlContentParser.formatArticleCount(widget.category.count)}${_totalPages > 1 ? '  •  صفحة $_currentPage من $_totalPages' : ''}'
        : null;

    return BoxedPageScaffold(
      repository: widget.repository,
      categories: widget.categories,
      title: widget.category.name,
      activeCategoryId: widget.category.id,
      onRefresh: () => _loadPage(_currentPage),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HomeSectionHeader(title: widget.category.name, subtitle: subtitle),
          const SizedBox(height: 16),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 240),
            switchInCurve: Curves.easeOutCubic,
            child: _loading
                ? const ArticleListSkeleton(key: ValueKey('loading'))
                : _error != null
                ? _ArchiveStateCard(
                    key: const ValueKey('error'),
                    palette: palette,
                    icon: Icons.wifi_off_rounded,
                    title: 'تعذر تحميل مقالات القسم',
                    message: _error!,
                    actionLabel: 'إعادة المحاولة',
                    onAction: () => _loadPage(_currentPage),
                  )
                : _posts.isEmpty
                ? _ArchiveStateCard(
                    key: const ValueKey('empty'),
                    palette: palette,
                    icon: Icons.article_outlined,
                    title: 'لا توجد مقالات في هذا القسم حالياً',
                    message: 'تحقق لاحقاً أو تصفح أقساماً أخرى من القائمة.',
                  )
                : SmoothSectionReveal(
                    key: ValueKey('page-$_currentPage'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ModernPostGrid(
                          posts: _posts,
                          onPostTap: (post) => openPostDetail(
                            context,
                            repository: widget.repository,
                            categories: widget.categories,
                            post: post,
                            siblingPosts: _posts,
                          ),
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
          ),
        ],
      ),
    );
  }
}

class _ArchiveStateCard extends StatelessWidget {
  const _ArchiveStateCard({
    super.key,
    required this.palette,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final AppPalette palette;
  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 34),
      decoration: modernCardDecoration(palette, radius: 18, elevated: false),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: palette.accent.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 28, color: palette.accent),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            style: AppTheme.headingStyle(palette, fontSize: 16),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            message,
            style: AppTheme.metaStyle(palette, fontSize: 13),
            textAlign: TextAlign.center,
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: onAction,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: Text(actionLabel!),
            ),
          ],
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
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (currentPage > 1)
          _PageButton(
            label: 'السابق',
            icon: Icons.chevron_right_rounded,
            onTap: () => onPageSelected(currentPage - 1),
          ),
        for (var i = 0; i < sorted.length; i++) ...[
          if (i > 0 && sorted[i] - sorted[i - 1] > 1)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Text(
                '…',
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
            trailingIcon: Icons.chevron_left_rounded,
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
    this.icon,
    this.trailingIcon,
  });

  final String label;
  final bool isActive;
  final VoidCallback onTap;
  final IconData? icon;
  final IconData? trailingIcon;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Material(
      animationDuration: Duration.zero,
      color: isActive ? palette.primaryBrown : palette.cardWhite,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isActive ? palette.primaryBrown : palette.borderLight,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: isActive ? null : onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 16, color: palette.textPrimary),
                const SizedBox(width: 2),
              ],
              Text(
                label,
                style: AppTheme.headingStyle(
                  palette,
                  fontSize: 12.5,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
                  color: isActive ? Colors.white : palette.textPrimary,
                  height: 1.15,
                ),
              ),
              if (trailingIcon != null) ...[
                const SizedBox(width: 2),
                Icon(trailingIcon, size: 16, color: palette.textPrimary),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
