import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/blog_models.dart';
import '../services/wordpress_api_service.dart';
import 'html_content_parser.dart';

/// Instant local cache for home screen posts and categories (Stale-While-Revalidate pattern).
class HomeDataCache {
  static const String _kPostsCacheKey = 'home_cached_posts_v1';
  static const String _kCategoriesCacheKey = 'home_cached_categories_v1';

  static List<BlogPost>? _memoryPostsCache;
  static List<BlogCategory>? _memoryCategoriesCache;

  /// Loads cached home posts instantly from memory or SharedPreferences.
  static Future<List<BlogPost>?> getCachedPosts() async {
    if (_memoryPostsCache != null && _memoryPostsCache!.isNotEmpty) {
      return _memoryPostsCache;
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_kPostsCacheKey);
      if (jsonString != null && jsonString.isNotEmpty) {
        final decoded = jsonDecode(jsonString) as List<dynamic>;
        final posts = decoded
            .map((e) => _parsePostFromCache(e as Map<String, dynamic>))
            .toList();
        _memoryPostsCache = posts;
        return posts;
      }
    } catch (_) {}
    return null;
  }

  /// Loads cached categories instantly from memory or SharedPreferences.
  static Future<List<BlogCategory>?> getCachedCategories() async {
    if (_memoryCategoriesCache != null && _memoryCategoriesCache!.isNotEmpty) {
      return _memoryCategoriesCache;
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_kCategoriesCacheKey);
      if (jsonString != null && jsonString.isNotEmpty) {
        final decoded = jsonDecode(jsonString) as List<dynamic>;
        final categories = decoded
            .map((e) => BlogCategory.fromJson(e as Map<String, dynamic>))
            .toList();
        _memoryCategoriesCache = categories;
        return categories;
      }
    } catch (_) {}
    return null;
  }

  /// Saves fresh posts and categories into persistent storage for instant next boot.
  static Future<void> saveCache({
    required List<BlogPost> posts,
    required List<BlogCategory> categories,
  }) async {
    _memoryPostsCache = posts;
    _memoryCategoriesCache = categories;
    try {
      final prefs = await SharedPreferences.getInstance();

      final postsRaw = posts.take(10).map((p) => _serializePost(p)).toList();
      await prefs.setString(_kPostsCacheKey, jsonEncode(postsRaw));

      final catsRaw = categories
          .map(
            (c) => {
              'id': c.id,
              'name': c.name,
              'slug': c.slug,
              'count': c.count,
              'parent': c.parent,
              'description': c.description,
              'link': c.link,
            },
          )
          .toList();
      await prefs.setString(_kCategoriesCacheKey, jsonEncode(catsRaw));
    } catch (_) {}
  }

  static Map<String, dynamic> _serializePost(BlogPost p) {
    return {
      'id': p.id,
      'title': {'rendered': p.title},
      'excerpt': {'rendered': p.excerpt},
      'content': {'rendered': p.contentHtml},
      'date': p.date.toIso8601String(),
      'modified': p.modified.toIso8601String(),
      'link': p.link,
      'categories': p.categoryIds,
      'isVideo': p.isVideo,
      '_embedded': {
        'author': [
          {'name': p.authorName},
        ],
        if (p.featuredImageUrl != null)
          'wp:featuredmedia': [
            {
              'source_url': p.featuredImageUrl,
              'caption': {'rendered': p.featuredCaption ?? ''},
            },
          ],
        'wp:term': [
          p.categories
              .map(
                (c) => {
                  'id': c.id,
                  'name': c.name,
                  'slug': c.slug,
                  'taxonomy': 'category',
                },
              )
              .toList(),
        ],
      },
    };
  }

  static BlogPost _parsePostFromCache(Map<String, dynamic> json) {
    final rawTitle = (json['title'] is Map)
        ? (json['title']['rendered'] as String? ?? '')
        : (json['title'] as String? ?? '');
    final rawExcerpt = (json['excerpt'] is Map)
        ? (json['excerpt']['rendered'] as String? ?? '')
        : (json['excerpt'] as String? ?? '');
    final rawContent = (json['content'] is Map)
        ? (json['content']['rendered'] as String? ?? '')
        : (json['content'] as String? ?? '');

    final embedded = json['_embedded'] as Map<String, dynamic>?;
    final authorList = embedded?['author'] as List<dynamic>?;
    var authorName = 'حوارات وإلزامات';
    if (authorList != null && authorList.isNotEmpty) {
      final first = authorList.first as Map<String, dynamic>?;
      final name = first?['name'] as String?;
      if (name != null && name.trim().isNotEmpty) {
        authorName = normalizeAuthorName(name);
      }
    }

    String? featuredImageUrl;
    String? featuredCaption;
    final mediaList = embedded?['wp:featuredmedia'] as List<dynamic>?;
    if (mediaList != null && mediaList.isNotEmpty) {
      final firstMedia = mediaList.first as Map<String, dynamic>?;
      featuredImageUrl = firstMedia?['source_url'] as String?;
      final capObj = firstMedia?['caption'] as Map<String, dynamic>?;
      if (capObj != null) {
        featuredCaption = capObj['rendered'] as String?;
      }
    }

    final categoryIds = ((json['categories'] as List<dynamic>?) ?? const [])
        .map((e) => (e as num).toInt())
        .toList();

    return BlogPost(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: rawTitle,
      excerpt: rawExcerpt,
      contentHtml: rawContent,
      contentBlocks: HtmlContentParser.parseContentBlocks(rawContent),
      date:
          DateTime.tryParse((json['date'] as String?) ?? '') ?? DateTime.now(),
      modified:
          DateTime.tryParse((json['modified'] as String?) ?? '') ??
          DateTime.now(),
      authorName: authorName,
      link: (json['link'] as String?) ?? 'https://7ewaratwelzamat.com/',
      featuredImageUrl: featuredImageUrl,
      featuredCaption: featuredCaption,
      categoryIds: categoryIds,
      categories: const [],
      tags: const [],
      commentCount: 0,
      isVideo: (json['isVideo'] as bool?) ?? false,
    );
  }
}
