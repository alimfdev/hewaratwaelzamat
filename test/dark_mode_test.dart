import 'package:flutter_test/flutter_test.dart';

import 'package:hewarat_welzamat/main.dart';
import 'package:hewarat_welzamat/services/wordpress_api_service.dart';
import 'package:hewarat_welzamat/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({'appearance_mode': 'light'});
  });

  testWidgets('appearance can be switched from the drawer and the nav bar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(HewaratApp(repository: SampleBlogData()));
    await tester.pumpAndSettle();

    var context = tester.element(find.byType(Scaffold).first);
    expect(Theme.of(context).brightness, Brightness.light);
    expect(AppPalette.of(context).isDark, isFalse);

    // Side menu offers follow-device, light and dark.
    await tester.tap(find.byIcon(Icons.menu).first);
    await tester.pumpAndSettle();
    expect(find.text('مظهر التطبيق'), findsOneWidget);
    expect(find.text('داكن'), findsOneWidget);
    expect(find.text('فاتح'), findsOneWidget);
    expect(find.text('حسب إعداد الجهاز'), findsOneWidget);

    await tester.tap(find.text('داكن'));
    await tester.pumpAndSettle();

    context = tester.element(find.byType(Scaffold).first);
    expect(Theme.of(context).brightness, Brightness.dark);
    expect(AppPalette.of(context).isDark, isTrue);
    expect(
      AppPalette.of(context).cardWhite,
      isNot(AppPalette.light.cardWhite),
    );

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('appearance_mode'), 'dark');

    // Close the drawer, then flip back with the sun button in the nav bar.
    await tester.tap(find.byIcon(Icons.close).first);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.light_mode_outlined), findsOneWidget);
    await tester.tap(find.byIcon(Icons.light_mode_outlined));
    await tester.pumpAndSettle();

    context = tester.element(find.byType(Scaffold).first);
    expect(Theme.of(context).brightness, Brightness.light);
    expect(prefs.getString('appearance_mode'), 'light');
  });

  testWidgets('follow-device mode reacts to the system brightness', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'appearance_mode': 'system'});
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    await tester.pumpWidget(HewaratApp(repository: SampleBlogData()));
    await tester.pumpAndSettle();

    final context = tester.element(find.byType(Scaffold).first);
    expect(Theme.of(context).brightness, Brightness.dark);
    expect(AppPalette.of(context).isDark, isTrue);
  });

  test('dark palette lifts dark article text for readability', () {
    const bodyText = Color(0xFF2D2D2D);
    final lifted = AppTheme.adaptContentColor(bodyText, AppPalette.dark);
    expect(lifted.computeLuminance(), greaterThan(bodyText.computeLuminance()));
    expect(
      AppTheme.adaptContentColor(bodyText, AppPalette.light),
      bodyText,
    );
  });
}
