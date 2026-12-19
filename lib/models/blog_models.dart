import 'dart:ui';

/// A WordPress category exposed by /wp-json/wp/v2/categories.
class BlogCategory {
  const BlogCategory({
    required this.id,
    required this.name,
    required this.slug,
    required this.count,
    this.parent = 0,
    this.description = '',
    this.link = '',
  });

  final int id;
  final String name;
  final String slug;
  final int count;
  final int parent;
  final String description;
  final String link;

  factory BlogCategory.fromJson(Map<String, dynamic> json) {
    return BlogCategory(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] as String?) ?? '',
      slug: (json['slug'] as String?) ?? '',
      count: (json['count'] as num?)?.toInt() ?? 0,
      parent: (json['parent'] as num?)?.toInt() ?? 0,
      description: (json['description'] as String?) ?? '',
      link: (json['link'] as String?) ?? '',
    );
  }
}

/// A WordPress tag exposed inside `_embedded['wp:term']`.
class BlogTag {
  const BlogTag({required this.id, required this.name, required this.slug});

  final int id;
  final String name;
  final String slug;

  factory BlogTag.fromJson(Map<String, dynamic> json) {
    return BlogTag(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] as String?) ?? '',
      slug: (json['slug'] as String?) ?? '',
    );
  }
}

/// Inline text run inside an article paragraph or heading.
class RichTextSpanData {
  const RichTextSpanData({
    required this.text,
    this.url,
    this.isBold = false,
    this.color,
  });

  final String text;
  final String? url;
  final bool isBold;
  final Color? color;
}

enum ContentBlockType {
  heading,
  paragraph,
  quote,
  image,
  videoLink,
  pdfLink,
  listItem,
}

/// Structured content block parsed from a WordPress post body.
class ContentBlock {
  const ContentBlock({
    required this.type,
    this.spans = const [],
    this.text = '',
    this.headingLevel = 2,
    this.color,
    this.imageUrl,
    this.caption,
    this.videoUrl,
    this.pdfUrl,
  });

  final ContentBlockType type;
  final List<RichTextSpanData> spans;
  final String text;
  final int headingLevel;
  final Color? color;
  final String? imageUrl;
  final String? caption;
  final String? videoUrl;
  final String? pdfUrl;
}

/// A WordPress blog post.
class BlogPost {
  const BlogPost({
    required this.id,
    required this.title,
    required this.excerpt,
    required this.contentHtml,
    required this.contentBlocks,
    required this.date,
    required this.modified,
    required this.authorName,
    required this.link,
    this.featuredImageUrl,
    this.featuredCaption,
    this.categoryIds = const [],
    this.categories = const [],
    this.tags = const [],
    this.commentCount = 0,
    this.isVideo = false,
  });

  final int id;
  final String title;
  final String excerpt;
  final String contentHtml;
  final List<ContentBlock> contentBlocks;
  final DateTime date;
  final DateTime modified;
  final String authorName;
  final String link;
  final String? featuredImageUrl;
  final String? featuredCaption;
  final List<int> categoryIds;
  final List<BlogCategory> categories;
  final List<BlogTag> tags;
  final int commentCount;
  final bool isVideo;

  String get primaryCategoryName {
    if (categories.isNotEmpty) {
      return categories.first.name;
    }
    return 'مقالات';
  }

  int? get primaryCategoryId {
    if (categories.isNotEmpty) {
      return categories.first.id;
    }
    if (categoryIds.isNotEmpty) {
      return categoryIds.first;
    }
    return null;
  }
}

/// Paginated response wrapper for WordPress post lists.
class PagedPosts {
  const PagedPosts({
    required this.posts,
    required this.totalPages,
    required this.totalPosts,
    required this.currentPage,
  });

  final List<BlogPost> posts;
  final int totalPages;
  final int totalPosts;
  final int currentPage;

  bool get hasMore => currentPage < totalPages;
}

/// A WordPress comment on a post.
class BlogComment {
  const BlogComment({
    required this.id,
    required this.authorName,
    required this.date,
    required this.content,
    this.avatarUrl,
  });

  final int id;
  final String authorName;
  final DateTime date;
  final String content;
  final String? avatarUrl;
}
