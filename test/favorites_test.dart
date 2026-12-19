import 'package:flutter_test/flutter_test.dart';
import 'package:hewarat_welzamat/models/blog_models.dart';
import 'package:hewarat_welzamat/utils/favorites_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('FavoritesStore Tests', () {
    test('loadFavorites returns empty list initially', () async {
      final favorites = await FavoritesStore.loadFavorites();
      expect(favorites, isEmpty);
    });

    test(
      'saveFavorites and loadFavorites persist blog posts correctly',
      () async {
        final samplePost = BlogPost(
          id: 101,
          title: 'مقالة تجريبية في المفضلة',
          excerpt: 'هذه المقالة محفوظة في المفضلة للاختبار.',
          contentHtml: '<p>محتوى المقالة التجريبية</p>',
          contentBlocks: const [],
          date: DateTime(2026, 12, 1),
          modified: DateTime(2026, 12, 1),
          authorName: 'كاتب تجريبي',
          link: 'https://7ewaratwelzamat.com/post-101',
        );

        await FavoritesStore.saveFavorites([samplePost]);

        final loaded = await FavoritesStore.loadFavorites();
        expect(loaded.length, equals(1));
        expect(loaded.first.id, equals(101));
        expect(loaded.first.title, equals('مقالة تجريبية في المفضلة'));
      },
    );
  });
}
