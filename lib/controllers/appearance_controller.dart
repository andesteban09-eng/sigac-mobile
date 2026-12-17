import 'package:material_ui/material_ui.dart';

import '../services/preferences_service.dart';

enum AppFontSize { system, large, extraLarge }

class AppearanceController extends ChangeNotifier {
  final PreferencesService _preferencesService;

  AppearanceController({required this._preferencesService});
  ThemeMode _themeMode = ThemeMode.system;

  AppFontSize _fontSize = AppFontSize.system;

  bool _isInitializing = true;
  bool _isSaving = false;
  bool _disposed = false;

  String? _error;

  ThemeMode get themeMode => _themeMode;

  AppFontSize get fontSize => _fontSize;

  bool get isInitializing => _isInitializing;

  bool get isSaving => _isSaving;

  bool get isBusy => _isInitializing || _isSaving;

  String? get error => _error;

  double get fontScale => switch (_fontSize) {
    AppFontSize.system => 1.0,
    AppFontSize.large => 1.2,
    AppFontSize.extraLarge => 1.4,
  };

  Future<void> initialize() async {
    if (_disposed) return;

    try {
      final values = await Future.wait<String?>([
        _preferencesService.getThemeMode(),
        _preferencesService.getFontSize(),
      ]);

      if (_disposed) return;

      _themeMode = ThemeMode.values.firstWhere(
        (mode) => mode.name == values[0],
        orElse: () => ThemeMode.system,
      );

      _fontSize = AppFontSize.values.firstWhere(
        (size) => size.name == values[1],
        orElse: () => AppFontSize.system,
      );
    } catch (_) {
      if (_disposed) return;

      _error = 'No fue posible cargar la configuración.';
    } finally {
      if (!_disposed) {
        _isInitializing = false;
        notifyListeners();
      }
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (mode == _themeMode) return;

    await _guardar(
      persistir: () => _preferencesService.setThemeMode(mode.name),
      aplicar: () {
        _themeMode = mode;
      },
    );
  }

  Future<void> setFontSize(AppFontSize size) async {
    if (size == _fontSize) return;

    await _guardar(
      persistir: () => _preferencesService.setFontSize(size.name),
      aplicar: () {
        _fontSize = size;
      },
    );
  }

  Future<void> _guardar({
    required Future<void> Function() persistir,
    required VoidCallback aplicar,
  }) async {
    if (_disposed || isBusy) return;

    _isSaving = true;
    _error = null;

    notifyListeners();

    try {
      await persistir();

      if (_disposed) return;

      aplicar();
    } catch (_) {
      if (_disposed) return;

      _error = 'No fue posible guardar la configuración.';
    } finally {
      if (!_disposed) {
        _isSaving = false;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;

    super.dispose();
  }
}
