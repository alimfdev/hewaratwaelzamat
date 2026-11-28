import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalCupertinoLocalizations, GlobalMaterialLocalizations;
import 'package:material_ui/material_ui.dart';

import 'screens/home_screen.dart';
import 'services/wordpress_api_service.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(HewaratApp());
}

/// Root widget for the native Flutter rebuild of 7ewaratwelzamat.com.
class HewaratApp extends StatefulWidget {
  HewaratApp({super.key, BlogRepository? repository})
    : repository = repository ?? WordPressApiService();

  final BlogRepository repository;

  @override
  State<HewaratApp> createState() => _HewaratAppState();
}

class _HewaratAppState extends State<HewaratApp> {
  @override
  void dispose() {
    widget.repository.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'موقع حوارات وإلزامات',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: AppTheme.buildTheme(),
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: HomeScreen(repository: widget.repository),
      ),
    );
  }
}
