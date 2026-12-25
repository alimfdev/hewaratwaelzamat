import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/blog_models.dart';
import '../utils/html_content_parser.dart';

/// Manages favorited blog posts with persistent SharedPreferences storage.
class FavoritesStore {
  static const String _key = 'favorite_posts_json_v1';

  static Future<List<BlogPost>> loadFavorites() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw == null || raw.isEmpty) return [];

      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((e) => postFromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveFavorites(List<BlogPost> favorites) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(favorites.map((p) => postToJson(p)).toList());
      await prefs.setString(_key, encoded);
    } catch (_) {}
  }

  static Map<String, dynamic> postToJson(BlogPost post) {
    return {
      'id': post.id,
      'title': post.title,
      'excerpt': post.excerpt,
      'contentHtml': post.contentHtml,
      'date': post.date.toIso8601String(),
      'modified': post.modified.toIso8601String(),
      'authorName': post.authorName,
      'link': post.link,
      'featuredImageUrl': post.featuredImageUrl,
      'featuredCaption': post.featuredCaption,
      'categoryIds': post.categoryIds,
      'categories': post.categories
          .map(
            (c) => {
              'id': c.id,
              'name': c.name,
              'slug': c.slug,
              'count': c.count,
            },
          )
          .toList(),
      'tags': post.tags
          .map((t) => {'id': t.id, 'name': t.name, 'slug': t.slug})
          .toList(),
      'commentCount': post.commentCount,
      'isVideo': post.isVideo,
    };
  }

  static BlogPost postFromJson(Map<String, dynamic> json) {
    final rawContent = (json['contentHtml'] as String?) ?? '';
    final rawTitle = (json['title'] as String?) ?? '';
    final rawExcerpt = (json['excerpt'] as String?) ?? '';

    final categories = ((json['categories'] as List<dynamic>?) ?? const [])
        .map((e) => BlogCategory.fromJson(e as Map<String, dynamic>))
        .toList();

    final tags = ((json['tags'] as List<dynamic>?) ?? const [])
        .map((e) => BlogTag.fromJson(e as Map<String, dynamic>))
        .toList();

    final categoryIds = ((json['categoryIds'] as List<dynamic>?) ?? const [])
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
      authorName: switch ((json['authorName'] as String?)?.trim()) {
        'حوارت وإالزامات' || 'HEWART' => 'حوارات وإلزامات',
        final name? => name,
        null => 'حوارات وإلزامات',
      },
      link: (json['link'] as String?) ?? 'https://7ewaratwelzamat.com/',
      featuredImageUrl: json['featuredImageUrl'] as String?,
      featuredCaption: json['featuredCaption'] as String?,
      categoryIds: categoryIds,
      categories: categories,
      tags: tags,
      commentCount: (json['commentCount'] as num?)?.toInt() ?? 0,
      isVideo: (json['isVideo'] as bool?) ?? false,
    );
  }
}

/// Inherited scope so any screen, card, header or drawer can check/toggle favorites.
class FavoritesScope extends InheritedWidget {
  const FavoritesScope({
    super.key,
    required this.favorites,
    required this.isFavorite,
    required this.toggleFavorite,
    required this.clearAllFavorites,
    required super.child,
  });

  final List<BlogPost> favorites;
  final bool Function(int postId) isFavorite;
  final Future<void> Function(BlogPost post, [BuildContext? context])
  toggleFavorite;
  final Future<void> Function([BuildContext? context]) clearAllFavorites;

  static FavoritesScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FavoritesScope>();

  static FavoritesScope of(BuildContext context) {
    final scope = maybeOf(context);
    assert(scope != null, 'FavoritesScope not found in widget tree');
    return scope!;
  }

  @override
  bool updateShouldNotify(FavoritesScope oldWidget) =>
      favorites != oldWidget.favorites;
}
