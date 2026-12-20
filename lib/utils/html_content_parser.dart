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
        if (imgSrc != null && imgSrc.startsWith('http')) {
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
            r'https?://(?:www\.)?(?:youtube\.com/(?:watch\?v=|embed/)|youtu\.be/)[\w-]+',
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

    // 4. Compact consecutive paragraph / list item blocks in chunks (max ~2000 chars per block)
    // to optimize performance and prevent widget tree bloat or huge SelectableText overflow.
    final compactedBlocks = <ContentBlock>[];
    for (final block in blocks) {
      if ((block.type == ContentBlockType.paragraph ||
              block.type == ContentBlockType.listItem) &&
          compactedBlocks.isNotEmpty &&
          compactedBlocks.last.type == block.type &&
          compactedBlocks.last.text.length < 2000) {
        final last = compactedBlocks.removeLast();
        final combinedText = '${last.text}\n\n${block.text}';
        final combinedSpans = <RichTextSpanData>[...last.spans, ...block.spans];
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

    // 5. Filter out trailing boilerplate sections (قناة اليوتيوب, مواضيع شبيهة, مواضيع مشابهة)
    final filteredBlocks = <ContentBlock>[];
    for (var block in compactedBlocks) {
      final text = block.text;
      final trimmed = text.trim();

      if (trimmed == 'قناة اليوتيوب' ||
          trimmed == 'مواضيع شبيهة' ||
          trimmed == 'مواضيع مشابهة' ||
          trimmed.contains('youtube.com/@menbar_zedan')) {
        break;
      }

      if (text.contains('مواضيع شبيهة') ||
          text.contains('مواضيع مشابهة') ||
          text.contains('قناة اليوتيوب')) {
        final idx = text.indexOf('مواضيع شبيهة');
        final idx2 = text.indexOf('مواضيع مشابهة');
        final idx3 = text.indexOf('قناة اليوتيوب');

        var cutIdx = text.length;
        for (final pos in [idx, idx2, idx3]) {
          if (pos != -1 && pos < cutIdx) {
            cutIdx = pos;
          }
        }

        if (cutIdx > 0 && cutIdx < text.length) {
          block = ContentBlock(
            type: block.type,
            text: text.substring(0, cutIdx).trim(),
            spans: block.spans,
            headingLevel: block.headingLevel,
            color: block.color,
            imageUrl: block.imageUrl,
            caption: block.caption,
            videoUrl: block.videoUrl,
            pdfUrl: block.pdfUrl,
          );
          if (block.text.isNotEmpty) {
            filteredBlocks.add(block);
          }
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
