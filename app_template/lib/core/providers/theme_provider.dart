import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';

class ThemeProvider extends ChangeNotifier with WidgetsBindingObserver {
  AppThemeMode _currentMode = AppThemeMode.beige;
  AppFont _currentFont = AppFont.handwritten; // Default to handwritten
  bool _isAutoMode = false;
  bool _isMinimalProfile = true; // Default to minimalist
  final SharedPreferences _prefs;

  AppThemeMode get currentMode => _currentMode;
  AppFont get currentFont => _currentFont;
  bool get isAutoMode => _isAutoMode;
  bool get isMinimalProfile => _isMinimalProfile;
  ThemeData get currentTheme =>
      AppTheme.instance.getTheme(_currentMode, font: _currentFont);

  ThemeProvider(this._prefs) {
    _loadTheme();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangePlatformBrightness() {
    if (_isAutoMode) {
      _updateThemeFromSystem();
    }
  }

  void _loadTheme() {
    _isAutoMode = _prefs.getBool('is_auto_mode') ?? false;
    _isMinimalProfile = _prefs.getBool('is_minimal_profile') ?? true;

    // Load Font
    final savedFont = _prefs.getString('font_mode');
    if (savedFont != null) {
      _currentFont = AppFont.values.firstWhere(
        (e) => e.toString() == savedFont,
        orElse: () => AppFont.handwritten,
      );
    }

    if (_isAutoMode) {
      _updateThemeFromSystem();
    } else {
      final savedMode = _prefs.getString('theme_mode');
      if (savedMode != null) {
        _currentMode = AppThemeMode.values.firstWhere(
          (e) => e.toString() == savedMode,
          orElse: () => AppThemeMode.beige,
        );
      }
    }
    notifyListeners();
  }

  void _updateThemeFromSystem() {
    final brightness =
        WidgetsBinding.instance.platformDispatcher.platformBrightness;
    final newMode =
        brightness == Brightness.dark ? AppThemeMode.night : AppThemeMode.beige;
    if (_currentMode != newMode) {
      _currentMode = newMode;
      notifyListeners();
    }
  }

  Future<void> setMinimalProfile(bool value) async {
    if (_isMinimalProfile == value) return;
    _isMinimalProfile = value;
    await _prefs.setBool('is_minimal_profile', value);
    notifyListeners();
  }

  Future<void> setAutoMode(bool value) async {
    if (_isAutoMode == value) return;
    _isAutoMode = value;
    await _prefs.setBool('is_auto_mode', value);

    if (value) {
      _updateThemeFromSystem();
    }
    notifyListeners();
  }

  Future<void> setFont(AppFont font) async {
    if (_currentFont == font) return;
    _currentFont = font;
    await _prefs.setString('font_mode', font.toString());
    notifyListeners();
  }

  Future<void> setTheme(AppThemeMode mode) async {
    if (_isAutoMode) {
      _isAutoMode = false;
      await _prefs.setBool('is_auto_mode', false);
    }

    if (_currentMode == mode) return;
    _currentMode = mode;
    await _prefs.setString('theme_mode', mode.toString());
    notifyListeners();
  }
}
