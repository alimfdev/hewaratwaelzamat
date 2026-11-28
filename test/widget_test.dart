import 'package:flutter_test/flutter_test.dart';

import 'package:hewarat_welzamat/main.dart';
import 'package:hewarat_welzamat/services/wordpress_api_service.dart';

void main() {
  testWidgets('HewaratApp smoke test', (WidgetTester tester) async {
    // Build our app using SampleBlogData repository to avoid network calls during testing.
    await tester.pumpWidget(HewaratApp(repository: SampleBlogData()));
    await tester.pumpAndSettle();

    // Verify that main title text is rendered.
    expect(find.text('موقع حوارات وإلزامات'), findsWidgets);
  });
}
