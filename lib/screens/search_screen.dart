import 'package:material_ui/material_ui.dart';

import '../models/blog_models.dart';
import '../services/wordpress_api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/boxed_page_scaffold.dart';
import '../widgets/post_cards.dart';
import '../widgets/site_chrome.dart';

/// Search screen backed by WordPress REST API `/posts?search=...`.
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
  String? _error;
  List<BlogPost> _results = const [];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _runSearch([String? overrideQuery]) async {
    final query = (overrideQuery ?? _controller.text).trim();
    if (query.isEmpty) return;

    setState(() {
      _loading = true;
      _hasSearched = true;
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

  @override
  Widget build(BuildContext context) {
    const suggestions = ['الحديث الصحيح', 'التقية', 'اسحاق بن عمار', 'الكافي'];

    return BoxedPageScaffold(
      repository: widget.repository,
      categories: widget.categories,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionHeaderBar(title: 'البحث في موقع حوارات وإلزامات'),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppPalette.of(context).cardWhite,
              border: Border.all(color: AppPalette.of(context).borderLight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        textInputAction: TextInputAction.search,
                        onSubmitted: (_) => _runSearch(),
                        decoration: const InputDecoration(
                          hintText: 'ابحث عن مقال أو كتاب أو مسألة...',
                          prefixIcon: Icon(Icons.search),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton(
                      onPressed: () => _runSearch(),
                      child: const Text('بحث'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final s in suggestions)
                      ActionChip(
                        label: Text(s, style: AppTheme.metaStyle(AppPalette.of(context), fontSize: 12)),
                        backgroundColor: AppPalette.of(context).surfaceIvory,
                        side: BorderSide(color: AppPalette.of(context).borderLight),
                        onPressed: () {
                          _controller.text = s;
                          _runSearch(s);
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                if (_loading)
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppPalette.of(context).accent,
                      ),
                    ),
                  )
                else if (_error != null)
                  Center(
                    child: Text(
                      _error!,
                      style: AppTheme.bodyStyle(AppPalette.of(context), fontSize: 14),
                    ),
                  )
                else if (_hasSearched && _results.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 30),
                    child: Center(
                      child: Text(
                        'لم يتم العثور على نتائج مطابقة.',
                        style: AppTheme.bodyStyle(AppPalette.of(context), fontSize: 15),
                      ),
                    ),
                  )
                else if (_results.isNotEmpty)
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final cols = constraints.maxWidth >= 820
                          ? 3
                          : (constraints.maxWidth >= 500 ? 2 : 1);
                      const spacing = 16.0;
                      final itemWidth =
                          (constraints.maxWidth - spacing * (cols - 1)) / cols;
                      return Wrap(
                        spacing: spacing,
                        runSpacing: 20,
                        children: [
                          for (final post in _results)
                            SizedBox(
                              width: itemWidth,
                              child: ClassicPostCard(
                                post: post,
                                onTap: () => openPostDetail(
                                  context,
                                  repository: widget.repository,
                                  categories: widget.categories,
                                  post: post,
                                  siblingPosts: _results,
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
