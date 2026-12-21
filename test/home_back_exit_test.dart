import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:hewarat_welzamat/main.dart';
import 'package:hewarat_welzamat/services/wordpress_api_service.dart';

void main() {
  testWidgets('HomeScreen requires double back press to exit', (
    WidgetTester tester,
  ) async {
    int popCalls = 0;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (MethodCall call) async {
        if (call.method == 'SystemNavigator.pop') {
          popCalls++;
        }
        return null;
      },
    );
    addTearDown(() {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      );
    });

    await tester.pumpWidget(HewaratApp(repository: SampleBlogData()));
    await tester.pumpAndSettle();

    // First back press shows Arabic confirmation SnackBar and does not exit.
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.text('اضغط رجوع مرة أخرى للخروج من التطبيق'), findsOneWidget);
    expect(popCalls, 0);

    // Wait past the 2-second window; next back press should prompt again.
    await tester.pump(const Duration(seconds: 3));
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.text('اضغط رجوع مرة أخرى للخروج من التطبيق'), findsOneWidget);
    expect(popCalls, 0);

    // Second back press within 2 seconds exits the app.
    await tester.pump(const Duration(milliseconds: 500));
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(popCalls, 1);
  });

  testWidgets('Back press closes open drawer before exit confirmation', (
    WidgetTester tester,
  ) async {
    int popCalls = 0;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (MethodCall call) async {
        if (call.method == 'SystemNavigator.pop') {
          popCalls++;
        }
        return null;
      },
    );
    addTearDown(() {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      );
    });

    await tester.pumpWidget(HewaratApp(repository: SampleBlogData()));
    await tester.pumpAndSettle();

    // Open the drawer on HomeScreen.
    final scaffoldState = tester.state<ScaffoldState>(find.byType(Scaffold));
    scaffoldState.openDrawer();
    await tester.pumpAndSettle();
    expect(scaffoldState.isDrawerOpen, isTrue);

    // Back press closes the drawer and does NOT show the exit prompt or exit.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(scaffoldState.isDrawerOpen, isFalse);
    expect(find.text('اضغط رجوع مرة أخرى للخروج من التطبيق'), findsNothing);
    expect(popCalls, 0);
  });
}
