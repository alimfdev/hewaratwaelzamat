import 'dart:convert';
import 'dart:ui';

import 'package:flutter/foundation.dart' show compute;
import 'package:http/http.dart' as http;

import '../models/blog_models.dart';
import '../utils/arabic_search_utils.dart';
import '../utils/html_content_parser.dart';

String normalizeAuthorName(String name) {
  final normalized = name.trim();
  if (normalized == 'حوارت وإالزامات' || normalized.toUpperCase() == 'HEWART') {
    return 'حوارات وإلزامات';
  }
  return normalized;
}

/// Repository contract for fetching categories, posts, and comments.
abstract class BlogRepository {
  Future<List<BlogCategory>> fetchCategories();

  Future<PagedPosts> fetchPosts({
    int page = 1,
    int perPage = 10,
    int? categoryId,
    String? search,
  });

  Future<List<BlogComment>> fetchComments(int postId);

  Future<String> submitComment({
    required int postId,
    required String authorName,
    required String authorEmail,
    String? authorUrl,
    required String content,
  });

  void dispose() {}
}

class WordPressApiException implements Exception {
  const WordPressApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

/// Live client for the 7ewaratwelzamat.com WordPress REST API v2.
class WordPressApiService implements BlogRepository {
  WordPressApiService({
    http.Client? client,
    this.baseUrl = 'https://7ewaratwelzamat.com/wp-json/wp/v2',
  }) : _client = client ?? http.Client();

  final http.Client _client;
  final String baseUrl;

  static const Duration _timeout = Duration(seconds: 15);

  Map<String, String> get _headers => const {
    'Accept': 'application/json',
    'User-Agent': 'HewaratWelzamatFlutterApp/1.0',
  };

  @override
  Future<List<BlogCategory>> fetchCategories() async {
    final uri = Uri.parse(
      '$baseUrl/categories?per_page=100&orderby=count&order=desc',
    );
    final response = await _client
        .get(uri, headers: _headers)
        .timeout(_timeout);
    if (response.statusCode != 200) {
      throw WordPressApiException(
        'تعذر تحميل الأقسام (${response.statusCode})',
        statusCode: response.statusCode,
      );
    }

    final decoded = jsonDecode(response.body) as List<dynamic>;
    return decoded
        .map((e) => BlogCategory.fromJson(e as Map<String, dynamic>))
        .where((c) => c.slug != 'uncategorized' && c.name.isNotEmpty)
        .toList();
  }

  @override
  Future<PagedPosts> fetchPosts({
    int page = 1,
    int perPage = 10,
    int? categoryId,
    String? search,
  }) async {
    if (search != null && search.trim().isNotEmpty) {
      return _fetchPostsWithSearch(
        page: page,
        perPage: perPage,
        categoryId: categoryId,
        searchQuery: search.trim(),
      );
    }

    final params = <String, String>{
      '_embed': '1',
      'page': '$page',
      'per_page': '$perPage',
    };
    if (categoryId != null) {
      params['categories'] = '$categoryId';
    }

    final uri = Uri.parse('$baseUrl/posts').replace(queryParameters: params);
    final response = await _client
        .get(uri, headers: _headers)
        .timeout(_timeout);

    if (response.statusCode != 200) {
      throw WordPressApiException(
        'تعذر تحميل المقالات (${response.statusCode})',
        statusCode: response.statusCode,
      );
    }

    final totalPages =
        int.tryParse(response.headers['x-wp-totalpages'] ?? '1') ?? 1;
    final totalPosts = int.tryParse(response.headers['x-wp-total'] ?? '0') ?? 0;

    final posts = await _decodePosts(response.body);

    return PagedPosts(
      posts: posts,
      totalPages: totalPages,
      totalPosts: totalPosts,
      currentPage: page,
    );
  }

  Future<PagedPosts> _fetchPostsWithSearch({
    required int page,
    required int perPage,
    int? categoryId,
    required String searchQuery,
  }) async {
    final variants = ArabicSearchUtils.generateSearchVariants(searchQuery);
    final primaryQuery = variants.isNotEmpty ? variants.first : searchQuery;

    Future<PagedPosts?> fetchSingleQuery(String query) async {
      final params = <String, String>{
        '_embed': '1',
        'page': '$page',
        'per_page': '$perPage',
        'search': query,
      };
      if (categoryId != null) {
        params['categories'] = '$categoryId';
      }

      final uri = Uri.parse('$baseUrl/posts').replace(queryParameters: params);
      try {
        final response = await _client
            .get(uri, headers: _headers)
            .timeout(_timeout);
        if (response.statusCode == 200) {
          final pages =
              int.tryParse(response.headers['x-wp-totalpages'] ?? '1') ?? 1;
          final total =
              int.tryParse(response.headers['x-wp-total'] ?? '0') ?? 0;

          final posts = await _decodePosts(response.body);

          return PagedPosts(
            posts: posts,
            totalPages: pages,
            totalPosts: total,
            currentPage: page,
          );
        }
      } catch (_) {}
      return null;
    }

    // 1. Try primary search query first (1 network request)
    final primaryResult = await fetchSingleQuery(primaryQuery);
    if (primaryResult != null && primaryResult.posts.isNotEmpty) {
      final posts = primaryResult.posts;
      posts.sort((a, b) {
        final scoreA = ArabicSearchUtils.scoreMatch(
          a.title,
          a.excerpt,
          searchQuery,
        );
        final scoreB = ArabicSearchUtils.scoreMatch(
          b.title,
          b.excerpt,
          searchQuery,
        );
        return scoreB.compareTo(scoreA);
      });

      return PagedPosts(
        posts: posts,
        totalPages: primaryResult.totalPages,
        totalPosts: primaryResult.totalPosts,
        currentPage: page,
      );
    }

    // 2. Fallback: if primary search returns empty, try up to 2 alternative variants
    final fallbackVariants = variants.skip(1).take(2);
    final seenIds = <int>{};
    final allPosts = <BlogPost>[];
    int maxTotalPages = 1;
    int maxTotalPosts = 0;

    for (final variant in fallbackVariants) {
      final res = await fetchSingleQuery(variant);
      if (res != null) {
        if (res.totalPages > maxTotalPages) maxTotalPages = res.totalPages;
        if (res.totalPosts > maxTotalPosts) maxTotalPosts = res.totalPosts;
        for (final p in res.posts) {
          if (seenIds.add(p.id)) {
            allPosts.add(p);
          }
        }
      }
    }

    allPosts.sort((a, b) {
      final scoreA = ArabicSearchUtils.scoreMatch(
        a.title,
        a.excerpt,
        searchQuery,
      );
      final scoreB = ArabicSearchUtils.scoreMatch(
        b.title,
        b.excerpt,
        searchQuery,
      );
      return scoreB.compareTo(scoreA);
    });

    return PagedPosts(
      posts: allPosts.take(perPage).toList(),
      totalPages: maxTotalPages,
      totalPosts: allPosts.length > maxTotalPosts
          ? allPosts.length
          : maxTotalPosts,
      currentPage: page,
    );
  }

  @override
  Future<List<BlogComment>> fetchComments(int postId) async {
    final uri = Uri.parse('$baseUrl/comments?post=$postId&per_page=50');
    final response = await _client
        .get(uri, headers: _headers)
        .timeout(_timeout);
    if (response.statusCode != 200) {
      return const [];
    }

    final decoded = jsonDecode(response.body) as List<dynamic>;
    return decoded.map((raw) {
      final map = raw as Map<String, dynamic>;
      final contentObj = map['content'] as Map<String, dynamic>?;
      final avatars = map['author_avatar_urls'] as Map<String, dynamic>?;
      return BlogComment(
        id: (map['id'] as num?)?.toInt() ?? 0,
        authorName: HtmlContentParser.decodeEntities(
          (map['author_name'] as String?) ?? 'زائر',
        ),
        date:
            DateTime.tryParse((map['date'] as String?) ?? '') ?? DateTime.now(),
        content: HtmlContentParser.stripHtml(
          (contentObj?['rendered'] as String?) ?? '',
        ),
        avatarUrl: avatars?['48'] as String?,
      );
    }).toList();
  }

  @override
  Future<String> submitComment({
    required int postId,
    required String authorName,
    required String authorEmail,
    String? authorUrl,
    required String content,
  }) async {
    final uri = Uri.parse('$baseUrl/comments');
    final body = <String, dynamic>{
      'post': postId,
      'author_name': authorName.trim(),
      'author_email': authorEmail.trim(),
      'content': content.trim(),
      if (authorUrl != null && authorUrl.trim().isNotEmpty)
        'author_url': authorUrl.trim(),
    };

    final response = await _client
        .post(
          uri,
          headers: {
            ..._headers,
            'Content-Type': 'application/json; charset=UTF-8',
          },
          body: jsonEncode(body),
        )
        .timeout(_timeout);

    if (response.statusCode == 201 || response.statusCode == 200) {
      return 'تم إرسال تعليقك بنجاح، وسيظهر بعد المراجعة.';
    }

    String message = 'لم يتم قبول التعليق مباشرة من الخادم.';
    try {
      final errorJson = jsonDecode(response.body) as Map<String, dynamic>;
      final serverMessage = errorJson['message'] as String?;
      if (serverMessage != null && serverMessage.isNotEmpty) {
        message = HtmlContentParser.stripHtml(serverMessage);
      }
    } catch (_) {}
    throw WordPressApiException(message, statusCode: response.statusCode);
  }

  @override
  void dispose() {
    _client.close();
  }
}

const int _kBackgroundParseThresholdChars = 32768;

Future<List<BlogPost>> _decodePosts(String responseBody) {
  if (responseBody.length > _kBackgroundParseThresholdChars) {
    return compute(_parsePostsJson, responseBody);
  }
  return Future.value(_parsePostsJson(responseBody));
}

List<BlogPost> _parsePostsJson(String responseBody) {
  final decoded = jsonDecode(responseBody) as List<dynamic>;
  return decoded.map((e) => _parsePostJson(e as Map<String, dynamic>)).toList();
}

BlogPost _parsePostJson(Map<String, dynamic> json) {
  final titleObj = json['title'] as Map<String, dynamic>?;
  final excerptObj = json['excerpt'] as Map<String, dynamic>?;
  final contentObj = json['content'] as Map<String, dynamic>?;
  final embedded = json['_embedded'] as Map<String, dynamic>?;

  final rawTitle = (titleObj?['rendered'] as String?) ?? '';
  final rawExcerpt = (excerptObj?['rendered'] as String?) ?? '';
  final rawContent = (contentObj?['rendered'] as String?) ?? '';

  String authorName = 'حوارات وإلزامات';
  final authors = embedded?['author'] as List<dynamic>?;
  if (authors != null && authors.isNotEmpty) {
    final firstAuthor = authors.first as Map<String, dynamic>;
    final name = firstAuthor['name'] as String?;
    if (name != null && name.trim().isNotEmpty) {
      authorName = normalizeAuthorName(HtmlContentParser.decodeEntities(name));
    }
  }

  String? featuredImageUrl;
  String? featuredCaption;
  final mediaList = embedded?['wp:featuredmedia'] as List<dynamic>?;
  if (mediaList != null && mediaList.isNotEmpty) {
    final media = mediaList.first as Map<String, dynamic>;
    final mediaDetails = media['media_details'] as Map<String, dynamic>?;
    final sizes = mediaDetails?['sizes'] as Map<String, dynamic>?;
    final largeSize = sizes?['large'] as Map<String, dynamic>?;
    final mediumLarge = sizes?['medium_large'] as Map<String, dynamic>?;
    featuredImageUrl =
        (largeSize?['source_url'] as String?) ??
        (mediumLarge?['source_url'] as String?) ??
        (media['source_url'] as String?);
    final captionMap = media['caption'] as Map<String, dynamic>?;
    final captionRendered = captionMap?['rendered'] as String?;
    if (captionRendered != null && captionRendered.isNotEmpty) {
      final clean = HtmlContentParser.stripHtml(captionRendered);
      if (clean.isNotEmpty) featuredCaption = clean;
    }
  }

  final categories = <BlogCategory>[];
  final tags = <BlogTag>[];
  final terms = embedded?['wp:term'] as List<dynamic>?;
  if (terms != null) {
    for (final group in terms) {
      if (group is! List<dynamic>) continue;
      for (final item in group) {
        if (item is! Map<String, dynamic>) continue;
        final taxonomy = item['taxonomy'] as String?;
        if (taxonomy == 'category') {
          categories.add(BlogCategory.fromJson(item));
        } else if (taxonomy == 'post_tag') {
          tags.add(BlogTag.fromJson(item));
        }
      }
    }
  }

  final categoryIds = ((json['categories'] as List<dynamic>?) ?? const [])
      .map((e) => (e as num).toInt())
      .toList();

  final replies = embedded?['replies'] as List<dynamic>?;
  var commentCount = 0;
  if (replies != null && replies.isNotEmpty && replies.first is List) {
    commentCount = (replies.first as List).length;
  }

  final format = (json['format'] as String?) ?? 'standard';
  final videoIdFromRawJson =
      HtmlContentParser.extractYoutubeVideoId(rawContent) ??
      HtmlContentParser.extractYoutubeVideoId(rawExcerpt) ??
      HtmlContentParser.extractYoutubeVideoId(json['link'] as String?);

  var contentBlocks = HtmlContentParser.parseContentBlocks(rawContent);

  if (videoIdFromRawJson != null &&
      videoIdFromRawJson.isNotEmpty &&
      !contentBlocks.any(
        (b) =>
            b.videoUrl != null &&
            HtmlContentParser.extractYoutubeVideoId(b.videoUrl) ==
                videoIdFromRawJson,
      )) {
    final videoUrl = 'https://www.youtube.com/watch?v=$videoIdFromRawJson';
    contentBlocks = [
      ContentBlock(
        type: ContentBlockType.videoLink,
        text: 'تشغيل الفيديو المرتبط بالمقال',
        videoUrl: videoUrl,
      ),
      ...contentBlocks,
    ];
  }

  final isVideo =
      format == 'video' ||
      (videoIdFromRawJson != null && videoIdFromRawJson.isNotEmpty) ||
      categories.any(
        (c) =>
            c.name.contains('فيديو') ||
            c.name.contains('مرئيات') ||
            c.name.contains('قناة'),
      );

  return BlogPost(
    id: (json['id'] as num?)?.toInt() ?? 0,
    title: HtmlContentParser.stripHtml(rawTitle),
    excerpt: HtmlContentParser.stripHtml(rawExcerpt),
    contentHtml: rawContent,
    contentBlocks: contentBlocks,
    date: DateTime.tryParse((json['date'] as String?) ?? '') ?? DateTime.now(),
    modified:
        DateTime.tryParse((json['modified'] as String?) ?? '') ??
        DateTime.now(),
    authorName: authorName,
    link: (json['link'] as String?) ?? 'https://7ewaratwelzamat.com/',
    featuredImageUrl: featuredImageUrl,
    featuredCaption: featuredCaption,
    categoryIds: categoryIds,
    categories: categories,
    tags: tags,
    commentCount: commentCount,
    isVideo: isVideo,
  );
}

/// Offline / test sample data modeled directly on 7ewaratwelzamat.com's structure.
class SampleBlogData implements BlogRepository {
  static final List<BlogCategory> categories = [
    const BlogCategory(
      id: 101,
      name: 'كتب الرد على الشيعة',
      slug: 'books',
      count: 388,
    ),
    const BlogCategory(
      id: 102,
      name: 'الرد على شبهات الشيعة',
      slug: 'shubuhat',
      count: 295,
    ),
    const BlogCategory(id: 103, name: 'وثائق', slug: 'documents', count: 114),
    const BlogCategory(
      id: 104,
      name: 'الحوار السني الشيعي',
      slug: 'dialogue',
      count: 62,
    ),
    const BlogCategory(
      id: 105,
      name: 'علم الحديث عند الشيعة',
      slug: 'hadith',
      count: 15,
    ),
    const BlogCategory(id: 106, name: 'فيديو', slug: 'video', count: 7),
    const BlogCategory(
      id: 107,
      name: 'شبهات وبيانها',
      slug: 'clarifications',
      count: 6,
      parent: 106,
    ),
    const BlogCategory(
      id: 108,
      name: 'رد الشيعة على الشيعة',
      slug: 'shia-refutes',
      count: 5,
      parent: 106,
    ),
    const BlogCategory(
      id: 109,
      name: 'أخبار أهل السنة في العالم',
      slug: 'sunni-news',
      count: 3,
    ),
    const BlogCategory(
      id: 110,
      name: 'عقيدة أهل السنة والجماعة',
      slug: 'aqeedah',
      count: 3,
    ),
  ];

  static final List<BlogPost> posts = [
    BlogPost(
      id: 1,
      title: 'عِنْدَ الشِّيعَةِ: لَا يُرَدُّ الحَدِيثُ حَتَّى وَإِنْ كَانَ رَاوِيهِ فَطَحِيًّا كَافِرًا!',
      excerpt: 'اسحاق بن عمار فطحي المذهب فاسد العقيدة يروي مئات من اسانيد الشيعة يقول شيخهم محمد رضا السيستاني في كتاب قبسات...',
      contentHtml: '',
      featuredImageUrl: null,
      contentBlocks: const [
        ContentBlock(
          type: ContentBlockType.heading,
          text: 'يقول شيخهم محمد رضا السيستاني في كتاب قبسات من علم الرجال ج1 ص203:',
          headingLevel: 2,
          color: Color(0xFFC62828),
        ),
        ContentBlock(
          type: ContentBlockType.paragraph,
          text: 'ونظره الشريف إلى أن إسحاق بن عمار فطحي المذهب فلا تكون روايته صحيحة وفق المصطلح المتداول عند المتأخرين من كون الخبر الصحيح هو الذي يكون جميع رواته من الثقات صحيحي المذهب.',
        ),
        ContentBlock(
          type: ContentBlockType.paragraph,
          text: 'إن إسحاق بن عمار قد ذكر بهذا العنوان في أسانيد مئات الروايات، ومعظمها مما رواها عن الإمامين الصادق والكاظم، وروى بعضها عن غيرهما في أبواب الفقه والعبادات.',
        ),
      ],
      date: DateTime(2026, 11, 19),
      modified: DateTime(2026, 11, 21),
      authorName: 'حوارات وإلزامات',
      link: 'https://7ewaratwelzamat.com/',
      categoryIds: const [104],
      categories: [categories[3]],
      tags: const [
        BlogTag(
          id: 1,
          name: 'اسحاق بن عمار فطحي المذهب فاسد العقيدة',
          slug: 'ishaq',
        ),
      ],
    ),
    BlogPost(
      id: 2,
      title: 'الْحَدِيثُ الصَّحِيحُ عِنْدَ الشِّيعَةِ: صِحَّةٌ بِغَيْرِ اشْتِرَاطِ الْعَدَالَةِ...',
      excerpt: 'الحديث الصحيح عند الشيعة: هو مارواه الإمامي عن مثله إلى المعصوم لايستلزم العدالة وإن إعتراه شذوذ!',
      contentHtml: '',
      contentBlocks: const [
        ContentBlock(
          type: ContentBlockType.paragraph,
          text: 'الحديث الصحيح عند الشيعة: هو مارواه الإمامي عن مثله إلى المعصوم لا يستلزم العدالة وإن اعتراه شذوذ! دراسة موثقة من كتب القوم.',
        ),
      ],
      date: DateTime(2026, 11, 18),
      modified: DateTime(2026, 11, 18),
      authorName: 'حوارات وإلزامات',
      link: 'https://7ewaratwelzamat.com/',
      categoryIds: const [104, 105],
      categories: [categories[3], categories[4]],
    ),
    BlogPost(
      id: 3,
      title: 'عِنْدَ الشِّيعَةِ: صِحَّةُ السَّنَدِ لَا تَكْفِي لِقَبُولِ الرِّوَايَةِ إِذَا خَالَفَتِ العَقْلَ!',
      excerpt: 'تحقيق في ضوابط قبول الرواية عند الإمامية وموقفهم من الأخبار الصحاح إذا عارضت أصولهم.',
      contentHtml: '',
      contentBlocks: const [
        ContentBlock(
          type: ContentBlockType.paragraph,
          text: 'تحقيق علمي في منهج رد الروايات الصحيحة السند بدعوى مخالفة العقل أو وجود التقية.',
        ),
      ],
      date: DateTime(2026, 11, 26),
      modified: DateTime(2026, 11, 26),
      authorName: 'حوارات وإلزامات',
      link: 'https://7ewaratwelzamat.com/',
      categoryIds: const [105],
      categories: [categories[4]],
    ),
    BlogPost(
      id: 4,
      title: 'عِنْدَ تَعَارُضِ الرِّوَايَاتِ: مُخَالَفَةُ القُرْآنِ وَدَعْوَى التَّقِيَّةِ لِتَبْرِيرِ رَفْضِ الأَخْبَارِ!',
      excerpt: 'دراسة في مسألة تعارض الأخبار في كتب الحديث الشيعية وتبرير التناقض بدعوى التقية.',
      contentHtml: '',
      contentBlocks: const [
        ContentBlock(
          type: ContentBlockType.paragraph,
          text: 'كيف تعامل علماء الإمامية مع تعارض الروايات في الكافي والتهذيب والاستبصار.',
        ),
      ],
      date: DateTime(2026, 11, 15),
      modified: DateTime(2026, 11, 15),
      authorName: 'حوارات وإلزامات',
      link: 'https://7ewaratwelzamat.com/',
      categoryIds: const [105],
      categories: [categories[4]],
    ),
    BlogPost(
      id: 5,
      title: 'أَبُو بَصِيرٍ الأَعْمَى: رَاوٍ ثِقَةٌ تَكْشِفُ الرِّوَايَاتُ مَوَاقِفَهُ مَعَ النِّسَاءِ!',
      excerpt: 'عرض موثق لروايات أصول الكافي ورجال الكشي حول أبي بصير الأعمى.',
      contentHtml: '',
      contentBlocks: const [
        ContentBlock(
          type: ContentBlockType.paragraph,
          text: 'وثائق من كتب الرجال والحديث الشيعية حول مكانة أبي بصير وتناقض توثيقه.',
        ),
      ],
      date: DateTime(2026, 11, 10),
      modified: DateTime(2026, 11, 10),
      authorName: 'حوارات وإلزامات',
      link: 'https://7ewaratwelzamat.com/',
      categoryIds: const [105],
      categories: [categories[4]],
    ),
    BlogPost(
      id: 6,
      title: 'اطرح سؤالك في الأصول أيها الشيعي',
      excerpt: 'حوار مرئي ومناقشة أصولية هادئة حول قواعد الاستدلال.',
      contentHtml: '',
      contentBlocks: const [
        ContentBlock(
          type: ContentBlockType.videoLink,
          text: 'مشاهدة الفيديو على قناة منبر وزيدان',
          videoUrl: 'https://www.youtube.com/',
        ),
      ],
      date: DateTime(2024, 6, 9),
      modified: DateTime(2024, 6, 9),
      authorName: 'حوارات وإلزامات',
      link: 'https://7ewaratwelzamat.com/',
      categoryIds: const [109],
      categories: [categories[8]],
      isVideo: true,
    ),
    BlogPost(
      id: 7,
      title: 'شيعي يرفض سنة الحسين',
      excerpt: 'مقطع مرئي يوثق حوارا حول حجية السنة والمرويات.',
      contentHtml: '',
      contentBlocks: const [
        ContentBlock(
          type: ContentBlockType.videoLink,
          text: 'مشاهدة الفيديو على يوتيوب',
          videoUrl: 'https://www.youtube.com/',
        ),
      ],
      date: DateTime(2024, 6, 9),
      modified: DateTime(2024, 6, 9),
      authorName: 'حوارات وإلزامات',
      link: 'https://7ewaratwelzamat.com/',
      categoryIds: const [106, 109],
      categories: [categories[5]],
      isVideo: true,
    ),
    BlogPost(
      id: 8,
      title: 'إشكال قوي على الشيعة يقضي على انكارهم أنهم هم من قتل الحسين رضي الله عنه',
      excerpt: 'السؤال: هل الذي يحب نصرة الحسين بقلبه سني أم شيعي؟ هؤلاء أربعة نفر جاءوا من الكوفة...',
      contentHtml: '',
      contentBlocks: const [
        ContentBlock(
          type: ContentBlockType.paragraph,
          text: 'السؤال: هل الذي يحب نصرة الحسين بقلبه سني أم شيعي؟ عرض للنصوص التاريخية المعتبرة.',
        ),
      ],
      date: DateTime(2024, 8, 20),
      modified: DateTime(2024, 8, 20),
      authorName: 'حوارات وإلزامات',
      link: 'https://7ewaratwelzamat.com/',
      categoryIds: const [104, 106, 107],
      categories: [categories[3]],
    ),
  ];

  @override
  Future<List<BlogCategory>> fetchCategories() async => categories;

  @override
  Future<PagedPosts> fetchPosts({
    int page = 1,
    int perPage = 10,
    int? categoryId,
    String? search,
  }) async {
    var filtered = posts;
    if (categoryId != null) {
      filtered = filtered
          .where(
            (p) =>
                p.categoryIds.contains(categoryId) ||
                p.categories.any((c) => c.id == categoryId),
          )
          .toList();
    }
    if (search != null && search.trim().isNotEmpty) {
      final q = search.trim();
      filtered = filtered.where((p) {
        final contentText = p.contentBlocks.map((b) => b.text).join(' ');
        return ArabicSearchUtils.matches(p.title, q) ||
            ArabicSearchUtils.matches(p.excerpt, q) ||
            ArabicSearchUtils.matches(contentText, q) ||
            p.tags.any((t) => ArabicSearchUtils.matches(t.name, q));
      }).toList();

      filtered.sort((a, b) {
        final scoreA = ArabicSearchUtils.scoreMatch(a.title, a.excerpt, q);
        final scoreB = ArabicSearchUtils.scoreMatch(b.title, b.excerpt, q);
        return scoreB.compareTo(scoreA);
      });
    }
    return PagedPosts(
      posts: filtered.take(perPage).toList(),
      totalPages: 1,
      totalPosts: filtered.length,
      currentPage: page,
    );
  }

  @override
  Future<List<BlogComment>> fetchComments(int postId) async => const [];

  @override
  Future<String> submitComment({
    required int postId,
    required String authorName,
    required String authorEmail,
    String? authorUrl,
    required String content,
  }) async {
    return 'تم حفظ التعليق في وضع المعاينة المحلية.';
  }

  @override
  void dispose() {}
}
