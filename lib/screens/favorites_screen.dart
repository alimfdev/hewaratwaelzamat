import 'package:material_ui/material_ui.dart';

import '../models/blog_models.dart';
import '../services/wordpress_api_service.dart';
import '../theme/app_theme.dart';
import '../utils/favorites_store.dart';
import '../widgets/boxed_page_scaffold.dart';
import '../widgets/home_modern_widgets.dart';

/// Modern screen displaying the user's saved/bookmarked articles.
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({
    super.key,
    required this.repository,
    required this.categories,
  });

  final BlogRepository repository;
  final List<BlogCategory> categories;

  void _confirmClearAll(BuildContext context) {
    final palette = AppPalette.of(context);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'مسح المفضلة',
          style: AppTheme.headingStyle(palette, fontSize: 17),
        ),
        content: Text(
          'هل أنت متأكد من رغبتك في إزالة جميع المقالات من المفضلة؟',
          style: AppTheme.bodyStyle(palette, fontSize: 14.5, height: 1.6),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              FavoritesScope.of(context).clearAllFavorites(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: palette.headingRed,
            ),
            child: const Text('حذف الكل'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final favorites = FavoritesScope.of(context).favorites;
    final palette = AppPalette.of(context);

    return BoxedPageScaffold(
      repository: repository,
      categories: categories,
      title: 'المفضلة',
      showFavoritesAction: false,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: HomeSectionHeader(
                  title: 'المقالات المفضلة',
                  subtitle: favorites.isEmpty
                      ? 'لا توجد مقالات محفوظة بعد'
                      : '${favorites.length} مقال محفوظ للقراءة لاحقاً',
                ),
              ),
              if (favorites.isNotEmpty) ...[
                const SizedBox(width: 8),
                Material(
                  animationDuration: Duration.zero,
                  color: palette.headingRed.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => _confirmClearAll(context),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.delete_outline_rounded,
                            size: 16,
                            color: palette.headingRed,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'مسح الكل',
                            style: AppTheme.headingStyle(
                              palette,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: palette.headingRed,
                              height: 1.1,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),
          if (favorites.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 46),
              decoration: modernCardDecoration(
                palette,
                radius: 18,
                elevated: false,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      color: palette.accent.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.bookmark_border_rounded,
                      size: 34,
                      color: palette.accent,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'لم تقم بحفظ أي مقالات في المفضلة بعد',
                    style: AppTheme.headingStyle(palette, fontSize: 16.5),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'اضغط على أيقونة الإشارة المرجعية في أي مقال لحفظه والرجوع إليه في أي وقت.',
                    style: AppTheme.metaStyle(palette, fontSize: 13),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 22),
                  ElevatedButton.icon(
                    onPressed: () =>
                        Navigator.of(context).popUntil((r) => r.isFirst),
                    icon: const Icon(Icons.home_rounded, size: 18),
                    label: const Text('تصفح المقالات'),
                  ),
                ],
              ),
            )
          else
            SmoothSectionReveal(
              child: ModernPostGrid(
                posts: favorites,
                onPostTap: (post) => openPostDetail(
                  context,
                  repository: repository,
                  categories: categories,
                  post: post,
                  siblingPosts: favorites,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
