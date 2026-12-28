import 'package:material_ui/material_ui.dart';

import '../models/blog_models.dart';
import '../theme/app_theme.dart';

/// Utilities for decoding HTML entities, stripping tags, formatting Arabic dates,
/// and converting WordPress post HTML into native Flutter content blocks.
class HtmlContentParser {
  HtmlContentParser._();

  static const List<String> _arabicMonths = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  static const List<String> _arabicWeekdays = [
    'الإثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد',
  ];

  static String formatArabicDate(DateTime date) {
    final month = _arabicMonths[(date.month - 1).clamp(0, 11)];
    return '$month ${date.day}, ${date.year}';
  }

  static String formatTopBarDate(DateTime date) {
    final weekday = _arabicWeekdays[(date.weekday - 1).clamp(0, 6)];
    return '$weekday, ${formatArabicDate(date)}';
  }

  /// Formats article count according to Arabic grammatical rules (مقال, مقالان, مقالات, مقالاً).
  static String formatArticleCount(int count) {
    if (count == 1) return 'مقال واحد';
    if (count == 2) return 'مقالان';
    if (count >= 3 && count <= 10) {
      return '$count مقالات';
    } else {
      return '$count مقالاً';
    }
  }

  /// Known YouTube video IDs for specific video series titles.
  static const Map<String, String> knownVideoIds = {
    'واقعة الطَّف تعري العقيدة الشيعية ج1': '-gfCsSLJLu4',
    'واقعة الطَّف تعري العقيدة الشيعية ج2': '-gfCsSLJLu4',
    'واقعة الطَّف تعري العقيدة الشيعية ج3': '-gfCsSLJLu4',
    'واقعة الطَّف تعري العقيدة الشيعية ج4': '-gfCsSLJLu4',
    'صلح الحسن وتسويد وجوه الشيعة ج4': '-gfCsSLJLu4',
  };

  /// Extracts the 11-character YouTube Video ID from any YouTube URL format, iframe src, or JSON string,
  /// including watch?v=, live/, embed/, v/, and youtu.be/.
  static String? extractYoutubeVideoId(String? input) {
    if (input == null || input.trim().isEmpty) return null;

    final decoded = decodeEntities(input)
        .replaceAll(r'\/', '/')
        .replaceAll(r'\"', '"')
        .replaceAll('%3A', ':')
        .replaceAll('%2F', '/');

    // 1. Matches watch?v= (with optional query params before v=), embed/, live/, v/, or youtu.be/
    final regExp = RegExp(
      r'(?:youtube(?:-nocookie)?\.com/(?:watch\?(?:[^"\s<>]*&)?v=|embed/|live/|v/)|youtu\.be/)([\w-]{11})',
      caseSensitive: false,
    );
    final match = regExp.firstMatch(decoded);
    if (match != null && match.groupCount >= 1) {
      final id = match.group(1);
      if (id != null && id.length == 11) {
        return id;
      }
    }

    // 2. Fallback: search for ?v=11chars or &v=11chars or /embed/11chars or /live/11chars anywhere
    final fallbackMatch = RegExp(
      r'[?&]v=([\w-]{11})|/(?:embed|live|v)/([\w-]{11})',
      caseSensitive: false,
    ).firstMatch(decoded);
    if (fallbackMatch != null) {
      final id = fallbackMatch.group(1) ?? fallbackMatch.group(2);
      if (id != null && id.length == 11) {
        return id;
      }
    }

    return null;
  }

  /// Decodes common named and numeric HTML entities.
  static String decodeEntities(String input) {
    if (input.isEmpty) return '';
    var text = input
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#039;', "'")
        .replaceAll('&apos;', "'")
        .replaceAll('&ndash;', '–')
        .replaceAll('&mdash;', '—')
        .replaceAll('&hellip;', '...')
        .replaceAll('&laquo;', '«')
        .replaceAll('&raquo;', '»');

    text = text.replaceAllMapped(RegExp(r'&#(\d+);'), (match) {
      final code = int.tryParse(match.group(1) ?? '');
      if (code == null || code <= 0) return match.group(0) ?? '';
      return String.fromCharCode(code);
    });

    text = text.replaceAllMapped(RegExp(r'&#x([0-9a-fA-F]+);'), (match) {
      final code = int.tryParse(match.group(1) ?? '', radix: 16);
      if (code == null || code <= 0) return match.group(0) ?? '';
      return String.fromCharCode(code);
    });

    return text;
  }

  /// Strips all HTML tags and normalizes whitespace.
  static String stripHtml(String html) {
    if (html.isEmpty) return '';
    final withoutBreaks = html
        .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'</p>', caseSensitive: false), '\n');
    final stripped = withoutBreaks.replaceAll(RegExp(r'<[^>]*>'), ' ');
    return decodeEntities(stripped)
        .replaceAll(RegExp(r'[ \t\r]+'), ' ')
        .replaceAll(RegExp(r'\n\s*\n+'), '\n')
        .trim();
  }

  /// Parses WordPress rendered HTML into structured native Flutter blocks.
  static List<ContentBlock> parseContentBlocks(String html) {
    if (html.trim().isEmpty) return const [];

    final blocks = <ContentBlock>[];
    final normalized = html
        .replaceAll(RegExp(r'\r\n?'), '\n')
        .replaceAll(
          RegExp(r'<script[^>]*>[\s\S]*?</script>', caseSensitive: false),
          '',
        )
        .replaceAll(
          RegExp(r'<style[^>]*>[\s\S]*?</style>', caseSensitive: false),
          '',
        );

    // 0. Global check for YouTube video in the entire post HTML (iframe or URL)
    final videoId = extractYoutubeVideoId(normalized);
    if (videoId != null && videoId.isNotEmpty) {
      final globalYtUrl = 'https://www.youtube.com/watch?v=$videoId';
      if (!blocks.any(
        (b) =>
            b.videoUrl != null && extractYoutubeVideoId(b.videoUrl) == videoId,
      )) {
        blocks.insert(
          0,
          ContentBlock(
            type: ContentBlockType.videoLink,
            text: 'تشغيل الفيديو المرتبط بالمقال',
            videoUrl: globalYtUrl,
          ),
        );
      }
    }

    // 1. Check for PDF document links or PDF embedder viewers
    final pdfRegex = RegExp(
      r'<a\b[^>]*href=["\x27]([^"\x27]+\.pdf(?:\?[^"\x27]*)?)["\x27][^>]*>([\s\S]*?)</a>',
      caseSensitive: false,
    );
    for (final pdfMatch in pdfRegex.allMatches(normalized)) {
      final pdfUrl = decodeEntities(pdfMatch.group(1) ?? '');
      final label = stripHtml(pdfMatch.group(2) ?? '');
      if (pdfUrl.isNotEmpty &&
          !blocks.any(
            (b) => b.type == ContentBlockType.pdfLink && b.pdfUrl == pdfUrl,
          )) {
        blocks.add(
          ContentBlock(
            type: ContentBlockType.pdfLink,
            text: label.isNotEmpty ? label : 'تحميل وقراءة الكتاب (ملف PDF)',
            pdfUrl: pdfUrl,
          ),
        );
      }
    }

    // 2. Comprehensive block pattern matching headings, blockquotes, figures, iframes, list items, paragraphs, divs, tables, images
    final blockPattern = RegExp(
      r'(<h[1-6][^>]*>[\s\S]*?</h[1-6]>'
      r'|<blockquote[^>]*>[\s\S]*?</blockquote>'
      r'|<figure[^>]*>[\s\S]*?</figure>'
      r'|<iframe[^>]*>[\s\S]*?</iframe>'
      r'|<li[^>]*>[\s\S]*?</li>'
      r'|<p[^>]*>[\s\S]*?</p>'
      r'|<div[^>]*>[\s\S]*?</div>'
      r'|<table[^>]*>[\s\S]*?</table>'
      r'|<img[^>]+>)',
      caseSensitive: false,
    );

    final matches = blockPattern.allMatches(normalized).toList();

    for (final match in matches) {
      final raw = match.group(0) ?? '';
      final lower = raw.toLowerCase();

      // Skip outer divs that wrap nested block elements to prevent double rendering
      if (lower.startsWith('<div') &&
          RegExp(
            r'<(?:p|h[1-6]|blockquote|ul|ol|table|figure)\b',
            caseSensitive: false,
          ).hasMatch(raw)) {
        continue;
      }

      if (lower.startsWith('<h')) {
        final level = int.tryParse(lower.substring(2, 3)) ?? 2;
        final text = stripHtml(raw);
        if (text.isNotEmpty) {
          blocks.add(
            ContentBlock(
              type: ContentBlockType.heading,
              text: text,
              headingLevel: level,
              color: _extractColor(raw) ?? AppColors.headingRed,
              spans: _parseInlineSpans(raw),
            ),
          );
        }
      } else if (lower.startsWith('<blockquote')) {
        final text = stripHtml(raw);
        if (text.isNotEmpty) {
          blocks.add(
            ContentBlock(
              type: ContentBlockType.quote,
              text: text,
              spans: _parseInlineSpans(raw),
            ),
          );
        }
      } else if (lower.startsWith('<figure') || lower.startsWith('<img')) {
        final imgSrc =
            _extractAttribute(raw, 'src') ?? _extractAttribute(raw, 'data-src');
        final captionMatch = RegExp(
          r'<figcaption[^>]*>([\s\S]*?)</figcaption>',
          caseSensitive: false,
        ).firstMatch(raw);
        final caption = captionMatch != null
            ? stripHtml(captionMatch.group(1) ?? '')
            : null;

        final ytInFigure = RegExp(
          r'https?://(?:www\.)?(?:youtube(?:-nocookie)?\.com/(?:watch\?v=|embed/|live/|v/)|youtu\.be/)[\w-]+',
          caseSensitive: false,
        ).firstMatch(raw);

        if (ytInFigure != null) {
          final ytUrl = ytInFigure.group(0);
          if (ytUrl != null && !blocks.any((b) => b.videoUrl == ytUrl)) {
            blocks.add(
              ContentBlock(
                type: ContentBlockType.videoLink,
                text: 'تشغيل الفيديو المرتبط بالمقال',
                videoUrl: ytUrl,
              ),
            );
          }
        } else if (imgSrc != null && imgSrc.startsWith('http')) {
          if (!blocks.any(
            (b) => b.type == ContentBlockType.image && b.imageUrl == imgSrc,
          )) {
            blocks.add(
              ContentBlock(
                type: ContentBlockType.image,
                imageUrl: imgSrc,
                caption: caption?.isNotEmpty == true ? caption : null,
              ),
            );
          }
        } else {
          final text = stripHtml(raw);
          if (text.isNotEmpty) {
            blocks.add(
              ContentBlock(
                type: ContentBlockType.paragraph,
                text: text,
                spans: _parseInlineSpans(raw),
              ),
            );
          }
        }
      } else if (lower.startsWith('<iframe')) {
        final src = _extractAttribute(raw, 'src');
        if (src != null && src.isNotEmpty) {
          final normalizedUrl = src.startsWith('//') ? 'https:$src' : src;
          if (!blocks.any((b) => b.videoUrl == normalizedUrl)) {
            blocks.add(
              ContentBlock(
                type: ContentBlockType.videoLink,
                text: 'تشغيل الفيديو المرتبط بالمقال',
                videoUrl: normalizedUrl,
              ),
            );
          }
        }
      } else if (lower.startsWith('<li')) {
        final text = stripHtml(raw);
        if (text.isNotEmpty) {
          blocks.add(
            ContentBlock(
              type: ContentBlockType.listItem,
              text: text,
              spans: _parseInlineSpans(raw),
            ),
          );
        }
      } else {
        // Handle <p>, <div>, <table>
        final imgSrc =
            _extractAttribute(raw, 'src') ?? _extractAttribute(raw, 'data-src');
        if (imgSrc != null && imgSrc.startsWith('http')) {
          if (!blocks.any(
            (b) => b.type == ContentBlockType.image && b.imageUrl == imgSrc,
          )) {
            blocks.add(
              ContentBlock(type: ContentBlockType.image, imageUrl: imgSrc),
            );
          }
        }

        final text = stripHtml(raw);
        if (text.isNotEmpty) {
          final ytMatch = RegExp(
            r'https?://(?:www\.)?(?:youtube(?:-nocookie)?\.com/(?:watch\?v=|embed/|live/|v/)|youtu\.be/)[\w-]+',
            caseSensitive: false,
          ).firstMatch(text);
          if (ytMatch != null) {
            final ytUrl = ytMatch.group(0);
            if (ytUrl != null && !blocks.any((b) => b.videoUrl == ytUrl)) {
              blocks.add(
                ContentBlock(
                  type: ContentBlockType.videoLink,
                  text: 'تشغيل الفيديو المرتبط بالمقال',
                  videoUrl: ytUrl,
                ),
              );
            }
          } else {
            blocks.add(
              ContentBlock(
                type: ContentBlockType.paragraph,
                text: text,
                spans: _parseInlineSpans(raw),
              ),
            );
          }
        }
      }
    }

    // 3. Safety Fallback: Ensure no text content is lost
    final fullStrippedText = stripHtml(normalized);
    final blockTextLength = blocks.fold<int>(
      0,
      (sum, b) => sum + b.text.length,
    );

    if (fullStrippedText.isNotEmpty &&
        (blockTextLength == 0 ||
            blockTextLength < fullStrippedText.length * 0.3)) {
      final paragraphs = fullStrippedText
          .split(RegExp(r'\n\s*\n+'))
          .map((p) => p.trim())
          .where((p) => p.isNotEmpty);

      for (final p in paragraphs) {
        if (!blocks.any((b) => b.text.trim() == p)) {
          blocks.add(
            ContentBlock(
              type: ContentBlockType.paragraph,
              text: p,
              spans: [RichTextSpanData(text: p)],
            ),
          );
        }
      }
    }

    // Remove trailing blocks that are standalone raw URLs or source boilerplate links (preserving video blocks!)
    while (blocks.isNotEmpty &&
        _isStandaloneUrlOrBoilerplateBlock(blocks.last)) {
      blocks.removeLast();
    }

    // 4. Filter out trailing boilerplate sections (قناة اليوتيوب, مواضيع شبيهة, مواضيع مشابهة, related links)
    // BEFORE compacting so both plain text and rich spans are cleanly removed.
    final filteredBlocks = _stripTrailingBoilerplate(blocks);

    // 5. Compact consecutive paragraph / list item blocks in chunks (max ~2000 chars per block)
    // to optimize performance and prevent widget tree bloat or huge SelectableText overflow.
    final compactedBlocks = <ContentBlock>[];
    for (final block in filteredBlocks) {
      if ((block.type == ContentBlockType.paragraph ||
              block.type == ContentBlockType.listItem) &&
          compactedBlocks.isNotEmpty &&
          compactedBlocks.last.type == block.type &&
          compactedBlocks.last.text.length < 2000) {
        final last = compactedBlocks.removeLast();
        final combinedText = '${last.text}\n\n${block.text}';
        final combinedSpans = <RichTextSpanData>[
          ...last.spans,
          if (last.spans.isNotEmpty && block.spans.isNotEmpty)
            const RichTextSpanData(text: '\n\n'),
          ...block.spans,
        ];
        compactedBlocks.add(
          ContentBlock(
            type: block.type,
            text: combinedText,
            spans: combinedSpans,
          ),
        );
      } else {
        compactedBlocks.add(block);
      }
    }

    return compactedBlocks;
  }

  static const List<String> _trailingBoilerplateMarkers = [
    'مواضيع شبيهة',
    'مواضيع مشابهة',
    'مقالات شبيهة',
    'قناة اليوتيوب',
    'youtube.com/@menbar_zedan',
  ];

  static int _findBoilerplateIndex(String text) {
    var cutIdx = -1;
    for (final marker in _trailingBoilerplateMarkers) {
      final idx = text.indexOf(marker);
      if (idx != -1 && (cutIdx == -1 || idx < cutIdx)) {
        cutIdx = idx;
      }
    }
    return cutIdx;
  }

  static bool _isChannelUrl(String? url) =>
      url != null && url.toLowerCase().contains('youtube.com/@menbar_zedan');

  static bool _isStandaloneUrlOrBoilerplateBlock(ContentBlock block) {
    if (block.type == ContentBlockType.videoLink ||
        block.videoUrl != null ||
        block.imageUrl != null ||
        block.pdfUrl != null) {
      return false;
    }

    final trimmed = block.text.trim();
    if (trimmed.isEmpty) return true;

    final lower = trimmed.toLowerCase();

    // Pure URL lines
    if (lower.startsWith('http://') || lower.startsWith('https://')) {
      return true;
    }

    // Source or reference lines with URLs
    if ((lower.startsWith('المصدر') ||
            lower.startsWith('شاهد') ||
            lower.startsWith('رابط') ||
            lower.startsWith('source') ||
            lower.startsWith('link')) &&
        (lower.contains('http://') || lower.contains('https://'))) {
      return true;
    }

    // WordPress preview / internal permalink references at the end
    if (lower.contains('7ewaratwelzamat.com/?p=') ||
        lower.contains('preview=true')) {
      return true;
    }

    return false;
  }

  static List<RichTextSpanData> _truncateSpansAtBoilerplate(
    List<RichTextSpanData> spans,
  ) {
    final result = <RichTextSpanData>[];
    for (final span in spans) {
      if (_isChannelUrl(span.url)) {
        break;
      }
      final cutIdx = _findBoilerplateIndex(span.text);
      if (cutIdx != -1) {
        final prefix = span.text.substring(0, cutIdx).trimRight();
        if (prefix.isNotEmpty) {
          result.add(
            RichTextSpanData(
              text: prefix,
              url: span.url,
              isBold: span.isBold,
              color: span.color,
            ),
          );
        }
        break;
      }
      result.add(span);
    }
    return result;
  }

  static List<ContentBlock> _stripTrailingBoilerplate(
    List<ContentBlock> blocks,
  ) {
    final filteredBlocks = <ContentBlock>[];
    for (final block in blocks) {
      final text = block.text;
      final hasChannelSpan = block.spans.any((s) => _isChannelUrl(s.url));
      final cutIdx = _findBoilerplateIndex(text);

      if (cutIdx != -1 || hasChannelSpan) {
        final trimmedText = cutIdx == -1
            ? _truncateSpansAtBoilerplate(block.spans)
                  .map((s) => s.text)
                  .join()
                  .trim()
            : text.substring(0, cutIdx).trim();

        final trimmedSpans = _truncateSpansAtBoilerplate(block.spans);

        if (trimmedText.isNotEmpty && trimmedSpans.isNotEmpty) {
          filteredBlocks.add(
            ContentBlock(
              type: block.type,
              text: trimmedText,
              spans: trimmedSpans,
              headingLevel: block.headingLevel,
              color: block.color,
              imageUrl: block.imageUrl,
              caption: block.caption,
              videoUrl: block.videoUrl,
              pdfUrl: block.pdfUrl,
            ),
          );
        }
        break;
      }

      filteredBlocks.add(block);
    }
    return filteredBlocks;
  }

  static List<RichTextSpanData> _parseInlineSpans(String rawHtml) {
    final spans = <RichTextSpanData>[];
    final anchorRegex = RegExp(
      r'<a\b[^>]*href=["\x27]([^"\x27]+)["\x27][^>]*>([\s\S]*?)</a>',
      caseSensitive: false,
    );

    var cursor = 0;
    for (final match in anchorRegex.allMatches(rawHtml)) {
      if (match.start > cursor) {
        final before = stripHtml(rawHtml.substring(cursor, match.start));
        if (before.isNotEmpty) {
          spans.add(
            RichTextSpanData(text: '$before ', color: _extractColor(rawHtml)),
          );
        }
      }
      final href = decodeEntities(match.group(1) ?? '');
      final label = stripHtml(match.group(2) ?? '');
      if (label.isNotEmpty) {
        spans.add(
          RichTextSpanData(
            text: '$label ',
            url: href,
            isBold: true,
            color: AppColors.primaryBrown,
          ),
        );
      }
      cursor = match.end;
    }

    if (cursor < rawHtml.length) {
      final tail = stripHtml(rawHtml.substring(cursor));
      if (tail.isNotEmpty) {
        spans.add(RichTextSpanData(text: tail, color: _extractColor(rawHtml)));
      }
    }

    if (spans.isEmpty) {
      final plain = stripHtml(rawHtml);
      if (plain.isNotEmpty) {
        spans.add(RichTextSpanData(text: plain));
      }
    }
    return spans;
  }

  static String? _extractAttribute(String tag, String attr) {
    final regex = RegExp(
      '$attr\\s*=\\s*["\x27]([^"\x27]+)["\x27]',
      caseSensitive: false,
    );
    final m = regex.firstMatch(tag);
    return m != null ? decodeEntities(m.group(1) ?? '') : null;
  }

  static Color? _extractColor(String html) {
    final hexMatch = RegExp(
      r'color\s*:\s*#([0-9a-fA-F]{6})',
      caseSensitive: false,
    ).firstMatch(html);
    if (hexMatch != null) {
      final value = int.tryParse('FF${hexMatch.group(1)}', radix: 16);
      if (value != null) return Color(value);
    }
    if (RegExp(r'color\s*:\s*red\b', caseSensitive: false).hasMatch(html)) {
      return AppColors.headingRed;
    }
    return null;
  }
}
