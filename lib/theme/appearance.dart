import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Remembered appearance preference: follow the device, always light, always dark.
enum AppearanceMode { system, light, dark }

/// Reads and writes the appearance choice with shared_preferences.
class AppearanceStore {
  static const String _key = 'appearance_mode';

  static Future<AppearanceMode> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      for (final mode in AppearanceMode.values) {
        if (mode.name == raw) return mode;
      }
    } catch (_) {
      // Storage unavailable: fall back to following the device.
    }
    return AppearanceMode.system;
  }

  static Future<void> save(AppearanceMode mode) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, mode.name);
    } catch (_) {
      // Storage unavailable: the choice still lasts for this session.
    }
  }
}

/// Inherited scope so any screen, header or drawer can read and change the appearance.
class AppearanceScope extends InheritedWidget {
  const AppearanceScope({
    super.key,
    required this.mode,
    required this.isDark,
    required this.onChanged,
    required super.child,
  });

  final AppearanceMode mode;
  final bool isDark;
  final ValueChanged<AppearanceMode> onChanged;

  static AppearanceScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppearanceScope>();

  static AppearanceScope of(BuildContext context) {
    final scope = maybeOf(context);
    assert(scope != null, 'AppearanceScope not found in widget tree');
    return scope!;
  }

  @override
  bool updateShouldNotify(AppearanceScope oldWidget) =>
      mode != oldWidget.mode || isDark != oldWidget.isDark;
}
