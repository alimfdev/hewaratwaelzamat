import 'package:flutter_test/flutter_test.dart';
import 'package:hewarat_welzamat/screens/category_archive_screen.dart';
import 'package:hewarat_welzamat/screens/favorites_screen.dart';
import 'package:hewarat_welzamat/screens/info_screens.dart';
import 'package:hewarat_welzamat/screens/post_detail_screen.dart';
import 'package:hewarat_welzamat/screens/search_screen.dart';
import 'package:hewarat_welzamat/services/wordpress_api_service.dart';
import 'package:hewarat_welzamat/theme/app_theme.dart';
import 'package:hewarat_welzamat/theme/appearance.dart';
import 'package:hewarat_welzamat/utils/favorites_store.dart';
import 'package:material_ui/material_ui.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    localizationsDelegates: const [
      DefaultMaterialLocalizations.delegate,
      DefaultWidgetsLocalizations.delegate,
    ],
    locale: const Locale('ar'),
    theme: AppTheme.buildTheme(),
    home: AppearanceScope(
      mode: AppearanceMode.light,
      isDark: false,
      onChanged: (_) {},
      child: FavoritesScope(
        favorites: const [],
        isFavorite: (_) => false,
        toggleFavorite: (_, [_]) async {},
        clearAllFavorites: ([_]) async {},
        child: Directionality(textDirection: TextDirection.rtl, child: child),
      ),
    ),
  );
}

void main() {
  testWidgets('All modernized secondary screens render cleanly on 360x800', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final repo = SampleBlogData();
    final cats = await repo.fetchCategories();
    final paged = await repo.fetchPosts(perPage: 5);
    final post = paged.posts.first;

    // CategoryArchiveScreen
    await tester.pumpWidget(
      _wrap(
        CategoryArchiveScreen(
          repository: repo,
          categories: cats,
          category: cats.first,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(cats.first.name), findsWidgets);

    // SearchScreen
    await tester.pumpWidget(
      _wrap(SearchScreen(repository: repo, categories: cats)),
    );
    await tester.pumpAndSettle();
    expect(find.text('ابدأ البحث عن أي مسألة أو مقال'), findsOneWidget);

    // FavoritesScreen (empty state)
    await tester.pumpWidget(
      _wrap(FavoritesScreen(repository: repo, categories: cats)),
    );
    await tester.pumpAndSettle();
    expect(find.text('لم تقم بحفظ أي مقالات في المفضلة بعد'), findsOneWidget);

    // AboutScreen
    await tester.pumpWidget(
      _wrap(AboutScreen(repository: repo, categories: cats)),
    );
    await tester.pumpAndSettle();
    expect(find.text('رسالة المنصة'), findsOneWidget);

    // ContactScreen
    await tester.pumpWidget(
      _wrap(ContactScreen(repository: repo, categories: cats)),
    );
    await tester.pumpAndSettle();
    expect(find.text('تواصل معنا'), findsOneWidget);

    // PostDetailScreen with prev/next sibling cards
    await tester.pumpWidget(
      _wrap(
        PostDetailScreen(
          repository: repo,
          categories: cats,
          post: paged.posts[1],
          siblingPosts: paged.posts,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(paged.posts[1].title), findsWidgets);
    expect(find.text('السابق'), findsOneWidget);
    expect(find.text('التالي'), findsOneWidget);
    expect(post.title, isNotEmpty);
  });
}
