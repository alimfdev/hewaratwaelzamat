import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalCupertinoLocalizations, GlobalMaterialLocalizations;
import 'package:material_ui/material_ui.dart';

import 'screens/home_screen.dart';
import 'services/wordpress_api_service.dart';
import 'theme/app_theme.dart';
import 'theme/appearance.dart';

export 'theme/appearance.dart' show AppearanceMode, AppearanceStore, AppearanceScope;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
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
  AppearanceMode _appearance = AppearanceMode.system;
  bool _appearanceChosen = false;

  @override
  void initState() {
    super.initState();
    _restoreAppearance();
  }

  Future<void> _restoreAppearance() async {
    final stored = await AppearanceStore.load();
    if (mounted && !_appearanceChosen) {
      setState(() {
        _appearance = stored;
      });
    }
  }

  void _setAppearance(AppearanceMode mode) {
    _appearanceChosen = true;
    setState(() => _appearance = mode);
    AppearanceStore.save(mode);
  }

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
      darkTheme: AppTheme.buildDarkTheme(),
      themeMode: switch (_appearance) {
        AppearanceMode.light => ThemeMode.light,
        AppearanceMode.dark => ThemeMode.dark,
        AppearanceMode.system => ThemeMode.system,
      },
      builder: (context, child) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final palette = AppPalette.of(context);
        final overlayStyle =
            (isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
                .copyWith(
                  statusBarColor: Colors.transparent,
                  systemNavigationBarColor: palette.parchmentBg,
                  systemNavigationBarIconBrightness:
                      isDark ? Brightness.light : Brightness.dark,
                );
        return AppearanceScope(
          mode: _appearance,
          isDark: isDark,
          onChanged: _setAppearance,
          child: AnnotatedRegion<SystemUiOverlayStyle>(
            value: overlayStyle,
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: child ?? const SizedBox.shrink(),
            ),
          ),
        );
      },
      home: HomeScreen(repository: widget.repository),
    );
  }
}
