import 'package:material_ui/material_ui.dart';

import '../models/blog_models.dart';
import '../services/wordpress_api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/boxed_page_scaffold.dart';
import '../widgets/home_modern_widgets.dart';

/// Modern search screen backed by WordPress REST API `/posts?search=...`.
class SearchScreen extends StatefulWidget {
  const SearchScreen({
    super.key,
    required this.repository,
    required this.categories,
  });

  final BlogRepository repository;
  final List<BlogCategory> categories;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  bool _loading = false;
  bool _hasSearched = false;
  String _lastQuery = '';
  String? _error;
  List<BlogPost> _results = const [];

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    _controller.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    setState(() {});
  }

  Future<void> _runSearch([String? overrideQuery]) async {
    final query = (overrideQuery ?? _controller.text).trim();
    if (query.isEmpty) return;

    FocusScope.of(context).unfocus();
    setState(() {
      _loading = true;
      _hasSearched = true;
      _lastQuery = query;
      _error = null;
    });

    try {
      final paged = await widget.repository.fetchPosts(
        search: query,
        perPage: 15,
      );
      if (!mounted) return;
      setState(() {
        _results = paged.posts;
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

  void _clearSearch() {
    _controller.clear();
    setState(() {
      _hasSearched = false;
      _lastQuery = '';
      _results = const [];
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    const suggestions = ['الحديث الصحيح', 'التقية', 'اسحاق بن عمار', 'الكافي'];
    final palette = AppPalette.of(context);

    return BoxedPageScaffold(
      repository: widget.repository,
      categories: widget.categories,
      title: 'البحث',
      showSearchAction: false,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const HomeSectionHeader(
            title: 'البحث في المقالات والأبحاث',
            subtitle: 'ابحث بالعنوان أو الموضوع أو اسم الكتاب',
          ),
          const SizedBox(height: 14),
          // Rounded search input card
          Container(
            padding: const EdgeInsets.all(6),
            decoration: modernCardDecoration(palette, radius: 16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => _runSearch(),
                    decoration: InputDecoration(
                      hintText: 'ابحث عن مقال أو كتاب أو مسألة...',
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color: palette.accent,
                      ),
                      suffixIcon: _controller.text.isNotEmpty
                          ? IconButton(
                              tooltip: 'مسح',
                              onPressed: _clearSearch,
                              icon: Icon(
                                Icons.close_rounded,
                                size: 20,
                                color: palette.textMeta,
                              ),
                            )
                          : null,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                ElevatedButton(
                  onPressed: () => _runSearch(),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('بحث'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'مقترحات:',
                style: AppTheme.metaStyle(palette, fontSize: 12),
              ),
              for (final s in suggestions)
                Material(
                  animationDuration: Duration.zero,
                  color: palette.cardWhite,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide(color: palette.borderLight),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () {
                      _controller.text = s;
                      _runSearch(s);
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      child: Text(
                        s,
                        style: AppTheme.headingStyle(
                          palette,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: palette.textPrimary,
                          height: 1.15,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 22),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 240),
            switchInCurve: Curves.easeOutCubic,
            child: _loading
                ? const ArticleListSkeleton(key: ValueKey('loading'))
                : _error != null
                ? _SearchMessageCard(
                    key: const ValueKey('error'),
                    palette: palette,
                    icon: Icons.wifi_off_rounded,
                    title: 'تعذر إجراء البحث',
                    subtitle: _error!,
                    actionLabel: 'إعادة المحاولة',
                    onAction: () => _runSearch(_lastQuery),
                  )
                : !_hasSearched
                ? _SearchMessageCard(
                    key: const ValueKey('idle'),
                    palette: palette,
                    icon: Icons.manage_search_rounded,
                    title: 'ابدأ البحث عن أي مسألة أو مقال',
                    subtitle:
                        'اكتب كلمة البحث أعلاه أو اختر أحد المقترحات السريعة.',
                  )
                : _results.isEmpty
                ? _SearchMessageCard(
                    key: const ValueKey('empty'),
                    palette: palette,
                    icon: Icons.search_off_rounded,
                    title: 'لم يتم العثور على نتائج مطابقة',
                    subtitle:
                        'جرب كلمات أخرى أو صياغة أقصر للبحث عن "$_lastQuery".',
                  )
                : SmoothSectionReveal(
                    key: ValueKey('results-$_lastQuery-${_results.length}'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Text(
                            'نتائج البحث عن "$_lastQuery" (${_results.length})',
                            style: AppTheme.metaStyle(
                              palette,
                              fontSize: 12.5,
                              color: palette.accent,
                            ),
                          ),
                        ),
                        ModernPostGrid(
                          posts: _results,
                          onPostTap: (post) => openPostDetail(
                            context,
                            repository: widget.repository,
                            categories: widget.categories,
                            post: post,
                            siblingPosts: _results,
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

class _SearchMessageCard extends StatelessWidget {
  const _SearchMessageCard({
    super.key,
    required this.palette,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final AppPalette palette;
  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 36),
      decoration: modernCardDecoration(palette, radius: 18, elevated: false),
      child: Column(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: palette.accent.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 30, color: palette.accent),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            style: AppTheme.headingStyle(palette, fontSize: 16),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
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
