import 'package:flutter_test/flutter_test.dart';
import 'package:hewarat_welzamat/utils/html_content_parser.dart';

void main() {
  group('HtmlContentParser trailing boilerplate stripping', () {
    test('removes separate trailing YouTube and related article blocks', () {
      const html = '''
        <p><span style="color:red">سنبينه في شبهة إيذاء فاطمة؟</span> وأما حديث من آذى فاطمة فسنفرد له بحثا مستقلا. والحمد لله رب العالمين.</p>
        <p><a href="https://www.youtube.com/@menbar_zedan">قناة اليوتيوب</a></p>
        <p>مواضيع شبيهة</p>
        <p><a href="https://7ewaratwelzamat.com/post-123">لم يكن أبو بكر أعلم الصحابة بدلالة حديث مدينة العلم.</a></p>
      ''';

      final blocks = HtmlContentParser.parseContentBlocks(html);
      final combinedText = blocks.map((b) => b.text).join('\n');
      final combinedSpans = blocks
          .expand((b) => b.spans)
          .map((s) => s.text)
          .join();

      expect(combinedText, contains('والحمد لله رب العالمين.'));
      expect(combinedText, isNot(contains('قناة اليوتيوب')));
      expect(combinedText, isNot(contains('مواضيع شبيهة')));
      expect(combinedText, isNot(contains('لم يكن أبو بكر')));

      expect(combinedSpans, contains('والحمد لله رب العالمين.'));
      expect(combinedSpans, isNot(contains('قناة اليوتيوب')));
      expect(combinedSpans, isNot(contains('مواضيع شبيهة')));
      expect(combinedSpans, isNot(contains('لم يكن أبو بكر')));
    });

    test('truncates inline trailing boilerplate inside the same paragraph', () {
      const html = '''
        <p>مقدمة المقال هنا.</p>
        <p>والحمد لله رب العالمين.<a href="https://www.youtube.com/@menbar_zedan">قناة اليوتيوب</a> مواضيع شبيهة <a href="https://7ewaratwelzamat.com/post-123">لم يكن أبو بكر أعلم الصحابة بدلالة حديث مدينة العلم.</a></p>
      ''';

      final blocks = HtmlContentParser.parseContentBlocks(html);
      final combinedText = blocks.map((b) => b.text).join('\n');
      final combinedSpans = blocks
          .expand((b) => b.spans)
          .map((s) => s.text)
          .join();

      expect(combinedText, contains('مقدمة المقال هنا.'));
      expect(combinedText, contains('والحمد لله رب العالمين.'));
      expect(combinedText, isNot(contains('قناة اليوتيوب')));
      expect(combinedText, isNot(contains('مواضيع شبيهة')));
      expect(combinedText, isNot(contains('لم يكن أبو بكر')));

      expect(combinedSpans, contains('مقدمة المقال هنا.\n\n'));
      expect(combinedSpans, contains('والحمد لله رب العالمين.'));
      expect(combinedSpans, isNot(contains('قناة اليوتيوب')));
      expect(combinedSpans, isNot(contains('مواضيع شبيهة')));
      expect(combinedSpans, isNot(contains('لم يكن أبو بكر')));
    });

    test('handles مواضيع مشابهة and مقالات شبيهة variants', () {
      const html = '''
        <p>نهاية البحث.</p>
        <p>مواضيع مشابهة <a href="https://example.com/a">مقال آخر</a></p>
      ''';

      final blocks = HtmlContentParser.parseContentBlocks(html);
      final combinedSpans = blocks
          .expand((b) => b.spans)
          .map((s) => s.text)
          .join();

      expect(combinedSpans, contains('نهاية البحث.'));
      expect(combinedSpans, isNot(contains('مواضيع مشابهة')));
      expect(combinedSpans, isNot(contains('مقال آخر')));
    });
  });
}
