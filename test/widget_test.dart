import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:hewarat_welzamat/main.dart';
import 'package:hewarat_welzamat/services/wordpress_api_service.dart';

void main() {
  testWidgets('HewaratApp smoke test', (WidgetTester tester) async {
    // Build our app using SampleBlogData repository to avoid network calls during testing.
    await tester.pumpWidget(HewaratApp(repository: SampleBlogData()));
    await tester.pumpAndSettle();

    // App bar brand title renders immediately.
    expect(find.text('حوارات وإلزامات'), findsWidgets);

    // Scroll to the bottom so the lazy CustomScrollView builds the footer.
    await tester.scrollUntilVisible(
      find.textContaining('تطبيق حوارات وإلزامات'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('تطبيق حوارات وإلزامات'), findsWidgets);
  });

  testWidgets('Modern HomeScreen renders cleanly on compact phone viewport', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(HewaratApp(repository: SampleBlogData()));
    await tester.pumpAndSettle();

    expect(find.text('مختارات مرئية وعلمية'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('رد الشيعة على الشيعة').first,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('رد الشيعة على الشيعة').first);
    await tester.pumpAndSettle();
  });
}
