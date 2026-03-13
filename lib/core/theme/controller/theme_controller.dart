import 'package:flutter/material.dart';
import 'package:money_management/core/service/cache/cache_service.dart';
import 'package:flutter_riverpod/legacy.dart';

final themeControllerProvider =
    StateNotifierProvider<ThemeController, ThemeMode>((ref) {
      final cacheService = ref.watch(cacheServiceProvider);
      return ThemeController(cacheService);
    });

class ThemeController extends StateNotifier<ThemeMode> {
  ThemeController(this._cacheService) : super(ThemeMode.light) {
    _loadTheme();
  }

  final CacheService _cacheService;

  void _loadTheme() {
    final themeName = _cacheService.get<String>(CacheKey.themeMode);
    if (themeName != null) {
      state = ThemeMode.values.firstWhere(
        (e) => e.name == themeName,
        orElse: () => ThemeMode.light,
      );
    }
  }

  Future<void> toggleTheme() async {
    final newMode = state == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    state = newMode;
    await _cacheService.save<String>(CacheKey.themeMode, newMode.name);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    await _cacheService.save<String>(CacheKey.themeMode, mode.name);
  }
}
