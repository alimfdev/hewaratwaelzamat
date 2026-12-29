import 'dart:ui';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalCupertinoLocalizations, GlobalMaterialLocalizations;
import 'package:material_ui/material_ui.dart';

import 'models/blog_models.dart';
import 'screens/home_screen.dart';
import 'services/wordpress_api_service.dart';
import 'theme/app_theme.dart';
import 'theme/appearance.dart';
import 'utils/favorites_store.dart';

export 'theme/appearance.dart'
    show AppearanceMode, AppearanceStore, AppearanceScope;
export 'utils/favorites_store.dart' show FavoritesStore, FavoritesScope;

class SmoothWebScrollBehavior extends MaterialScrollBehavior {
  const SmoothWebScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.stylus,
  };

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics());
  }
}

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
  List<BlogPost> _favorites = const [];

  @override
  void initState() {
    super.initState();
    _restoreAppearance();
    _restoreFavorites();
  }

  Future<void> _restoreAppearance() async {
    final stored = await AppearanceStore.load();
    if (mounted && !_appearanceChosen) {
      setState(() {
        _appearance = stored;
      });
    }
  }

  Future<void> _restoreFavorites() async {
    final list = await FavoritesStore.loadFavorites();
    if (mounted) {
      setState(() => _favorites = list);
    }
  }

  bool _isFavorite(int postId) {
    return _favorites.any((p) => p.id == postId);
  }

  Future<void> _toggleFavorite(BlogPost post, [BuildContext? ctx]) async {
    final exists = _isFavorite(post.id);
    final updated = List<BlogPost>.from(_favorites);

    if (exists) {
      updated.removeWhere((p) => p.id == post.id);
    } else {
      updated.insert(0, post);
    }

    setState(() => _favorites = updated);
    await FavoritesStore.saveFavorites(updated);

    if (ctx != null && ctx.mounted) {
      ScaffoldMessenger.of(ctx).hideCurrentSnackBar();
      ScaffoldMessenger.of(ctx).showSnackBar(
        SnackBar(
          content: Text(
            exists
                ? 'تم إزالة المقال من المفضلة'
                : 'تم إضافة المقال إلى المفضلة',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _clearAllFavorites([BuildContext? ctx]) async {
    setState(() => _favorites = const []);
    await FavoritesStore.saveFavorites(const []);

    if (ctx != null && ctx.mounted) {
      ScaffoldMessenger.of(ctx).hideCurrentSnackBar();
      ScaffoldMessenger.of(ctx).showSnackBar(
        const SnackBar(
          content: Text('تم إزالة جميع المقالات من المفضلة'),
          duration: Duration(seconds: 2),
        ),
      );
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
      scrollBehavior: const SmoothWebScrollBehavior(),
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
                  systemNavigationBarIconBrightness: isDark
                      ? Brightness.light
                      : Brightness.dark,
                );
        return AppearanceScope(
          mode: _appearance,
          isDark: isDark,
          onChanged: _setAppearance,
          child: FavoritesScope(
            favorites: _favorites,
            isFavorite: _isFavorite,
            toggleFavorite: _toggleFavorite,
            clearAllFavorites: _clearAllFavorites,
            child: AnnotatedRegion<SystemUiOverlayStyle>(
              value: overlayStyle,
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: child ?? const SizedBox.shrink(),
              ),
            ),
          ),
        );
      },
      home: HomeScreen(repository: widget.repository),
    );
  }
}
