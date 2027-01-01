import 'package:flutter_test/flutter_test.dart';
import 'package:hewarat_welzamat/services/wordpress_api_service.dart';
import 'package:hewarat_welzamat/utils/arabic_search_utils.dart';

void main() {
  group('ArabicSearchUtils Tests', () {
    test(
      'normalize converts diacritics, hamzas, and taa marbouta correctly',
      () {
        expect(ArabicSearchUtils.normalize('فرأيتماني'), 'فرايتماني');
        expect(ArabicSearchUtils.normalize('فرايتماني'), 'فرايتماني');
        expect(ArabicSearchUtils.normalize('كاذبًا'), 'كاذبا');
        expect(ArabicSearchUtils.normalize('كاذبا'), 'كاذبا');
        expect(ArabicSearchUtils.normalize('التقية'), 'التقيه');
        expect(ArabicSearchUtils.normalize('التقيه'), 'التقيه');
        expect(ArabicSearchUtils.normalize('فطحي'), 'فطحي');
        expect(ArabicSearchUtils.normalize('فطحى'), 'فطحي');
        expect(ArabicSearchUtils.normalize('إسحاق'), 'اسحاق');
        expect(ArabicSearchUtils.normalize('آدم'), 'ادم');
      },
    );

    test('matches handles hamza and tanween variations', () {
      const title = 'قول عمر: «فرأيتماني كاذبًا آثمًا غادرًا خائنًا»';

      // User typing without hamza & without tanween
      expect(ArabicSearchUtils.matches(title, 'فرايتماني'), isTrue);
      expect(ArabicSearchUtils.matches(title, 'كاذبا'), isTrue);

      // User typing with hamza & with tanween
      expect(ArabicSearchUtils.matches(title, 'فرأيتماني'), isTrue);
      expect(ArabicSearchUtils.matches(title, 'كاذبًا'), isTrue);

      // Multi-word search with variations
      expect(ArabicSearchUtils.matches(title, 'فرايتماني كاذبا'), isTrue);
      expect(ArabicSearchUtils.matches(title, 'عمر كاذبا غادرا'), isTrue);
    });

    test(
      'generateSearchVariants creates appropriate queries for WordPress API',
      () {
        final variants1 = ArabicSearchUtils.generateSearchVariants('فرايتماني');
        expect(variants1, contains('فرايتماني'));
        expect(variants1, contains('فرأيتماني'));

        final variants2 = ArabicSearchUtils.generateSearchVariants('كاذبا');
        expect(variants2, contains('كاذبا'));
        expect(variants2, contains('كاذبًا'));
        expect(variants2, contains('كاذب'));
      },
    );

    test(
      'SampleBlogData search matches diacritic and hamza variations',
      () async {
        final repo = SampleBlogData();

        // Search with plain alef
        final res1 = await repo.fetchPosts(search: 'اسحاق');
        expect(res1.posts.isNotEmpty, isTrue);
        expect(res1.posts.first.excerpt, contains('اسحاق'));

        // Search with hamza alef
        final res2 = await repo.fetchPosts(search: 'إسحاق');
        expect(res2.posts.isNotEmpty, isTrue);

        // Search with plain alef for "الحديث الصحيح"
        final res3 = await repo.fetchPosts(search: 'الحديث الصحيح');
        expect(res3.posts.isNotEmpty, isTrue);
      },
    );
  });
}
