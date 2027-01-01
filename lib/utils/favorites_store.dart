import 'dart:convert';

import 'package:flutter/foundation.dart' show compute;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/blog_models.dart';
import '../utils/html_content_parser.dart';

/// Manages favorited blog posts with persistent SharedPreferences storage.
class FavoritesStore {
  static const String _key = 'favorite_posts_json_v1';

  static const int _kBackgroundParseThresholdChars = 32768;

  static Future<List<BlogPost>> loadFavorites() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw == null || raw.isEmpty) return [];

      if (raw.length > _kBackgroundParseThresholdChars) {
        return await compute(_decodeFavoritesJson, raw);
      }
      return _decodeFavoritesJson(raw);
    } catch (_) {
      return [];
    }
  }

  static List<BlogPost> _decodeFavoritesJson(String raw) {
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded.map((e) => postFromJson(e as Map<String, dynamic>)).toList();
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

/// Reactive notifier managing favorites state without causing root-level app rebuilds.
class FavoritesNotifier extends ChangeNotifier {
  List<BlogPost> _favorites = const [];

  List<BlogPost> get favorites => _favorites;

  bool isFavorite(int postId) {
    return _favorites.any((p) => p.id == postId);
  }

  Future<void> load() async {
    final list = await FavoritesStore.loadFavorites();
    _favorites = list;
    notifyListeners();
  }

  Future<void> toggleFavorite(BlogPost post, [BuildContext? ctx]) async {
    final exists = isFavorite(post.id);
    final updated = List<BlogPost>.from(_favorites);

    if (exists) {
      updated.removeWhere((p) => p.id == post.id);
    } else {
      updated.insert(0, post);
    }

    _favorites = updated;
    notifyListeners();
    await FavoritesStore.saveFavorites(updated);

    if (ctx != null && ctx.mounted) {
      ScaffoldMessenger.of(ctx).hideCurrentSnackBar();
      ScaffoldMessenger.of(ctx).showSnackBar(
        SnackBar(
          content: Text(
            exists
                ? 'تم إزالة المقال من المفضلة'
                : 'تم إضافة المقال إلى المفضلة',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> clearAllFavorites([BuildContext? ctx]) async {
    if (_favorites.isEmpty) return;
    _favorites = const [];
    notifyListeners();
    await FavoritesStore.saveFavorites(const []);

    if (ctx != null && ctx.mounted) {
      ScaffoldMessenger.of(ctx).hideCurrentSnackBar();
      ScaffoldMessenger.of(ctx).showSnackBar(
        const SnackBar(
          content: Text('تم إزالة جميع المقالات من المفضلة'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }
}

/// Inherited scope so any screen, card, header or drawer can check/toggle favorites reactively.
class FavoritesScope extends InheritedNotifier<FavoritesNotifier> {
  const FavoritesScope({
    super.key,
    super.notifier,
    List<BlogPost>? favorites,
    bool Function(int postId)? isFavorite,
    Future<void> Function(BlogPost post, [BuildContext? context])?
    toggleFavorite,
    Future<void> Function([BuildContext? context])? clearAllFavorites,
    required super.child,
  }) : _fallbackFavorites = favorites,
       _fallbackIsFavorite = isFavorite,
       _fallbackToggleFavorite = toggleFavorite,
       _fallbackClearAllFavorites = clearAllFavorites;

  final List<BlogPost>? _fallbackFavorites;
  final bool Function(int postId)? _fallbackIsFavorite;
  final Future<void> Function(BlogPost post, [BuildContext? context])?
  _fallbackToggleFavorite;
  final Future<void> Function([BuildContext? context])?
  _fallbackClearAllFavorites;

  List<BlogPost> get favorites =>
      notifier?.favorites ?? _fallbackFavorites ?? const [];

  bool isFavorite(int postId) {
    final n = notifier;
    return n != null
        ? n.isFavorite(postId)
        : (_fallbackIsFavorite?.call(postId) ?? false);
  }

  Future<void> toggleFavorite(BlogPost post, [BuildContext? context]) async {
    final n = notifier;
    final fallback = _fallbackToggleFavorite;
    if (n != null) {
      await n.toggleFavorite(post, context);
    } else if (fallback != null) {
      await fallback(post, context);
    }
  }

  Future<void> clearAllFavorites([BuildContext? context]) async {
    final n = notifier;
    final fallback = _fallbackClearAllFavorites;
    if (n != null) {
      await n.clearAllFavorites(context);
    } else if (fallback != null) {
      await fallback(context);
    }
  }

  static FavoritesScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FavoritesScope>();

  static FavoritesScope of(BuildContext context) {
    final scope = maybeOf(context);
    assert(scope != null, 'FavoritesScope not found in widget tree');
    return scope!;
  }
}
