import 'package:material_ui/material_ui.dart';

import '../models/blog_models.dart';
import '../services/wordpress_api_service.dart';
import '../theme/app_theme.dart';
import '../utils/favorites_store.dart';
import '../widgets/boxed_page_scaffold.dart';
import '../widgets/post_cards.dart';
import '../widgets/site_chrome.dart';

/// Screen displaying the user's saved/bookmarked articles.
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({
    super.key,
    required this.repository,
    required this.categories,
  });

  final BlogRepository repository;
  final List<BlogCategory> categories;

  @override
  Widget build(BuildContext context) {
    final favorites = FavoritesScope.of(context).favorites;

    return BoxedPageScaffold(
      repository: repository,
      categories: categories,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeaderBar(title: 'المقالات المفضلة (${favorites.length})'),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppPalette.of(context).cardWhite,
              border: Border.all(color: AppPalette.of(context).borderLight),
            ),
            child: favorites.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 50),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.bookmark_border_rounded,
                          size: 64,
                          color: AppPalette.of(context).textMeta,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'لم تقم بحفظ أي مقالات في المفضلة بعد',
                          style: AppTheme.headingStyle(
                            AppPalette.of(context),
                            fontSize: 16,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'اضغط على أيقونة الإشارة المرجعية (المفضلة) في أي مقال لحفظه وقراءته لاحقاً.',
                          style: AppTheme.metaStyle(
                            AppPalette.of(context),
                            fontSize: 13,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton.icon(
                          onPressed: () =>
                              Navigator.of(context).popUntil((r) => r.isFirst),
                          icon: const Icon(Icons.home, size: 18),
                          label: const Text('تصفح المقالات'),
                        ),
                      ],
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton.icon(
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: const Text('مسح المفضلة'),
                                  content: const Text(
                                    'هل أنت تأكد من رغبتك في إزالة جميع المقالات من المفضلة؟',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(ctx),
                                      child: const Text('إلغاء'),
                                    ),
                                    TextButton(
                                      onPressed: () {
                                        Navigator.pop(ctx);
                                        FavoritesScope.of(context)
                                            .clearAllFavorites(context);
                                      },
                                      child: const Text('حذف الكل'),
                                    ),
                                  ],
                                ),
                              );
                            },
                            icon: const Icon(Icons.delete_outline, size: 18),
                            label: const Text('إزالة الكل'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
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
                              for (final post in favorites)
                                SizedBox(
                                  width: itemWidth,
                                  child: ClassicPostCard(
                                    post: post,
                                    onTap: () => openPostDetail(
                                      context,
                                      repository: repository,
                                      categories: categories,
                                      post: post,
                                      siblingPosts: favorites,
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
