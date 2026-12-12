import 'package:flutter/foundation.dart';

import '../services/preferences_service.dart';

class OnboardingController extends ChangeNotifier {
  final PreferencesService _preferencesService;

  OnboardingController({required PreferencesService preferencesService})
    : _preferencesService = preferencesService;

  bool _isInitializing = true;
  bool _isCompleted = false;
  bool _isLoading = false;

  int _currentPage = 0;

  String? _error;

  bool get isInitializing => _isInitializing;
  bool get isCompleted => _isCompleted;
  bool get isLoading => _isLoading;

  int get currentPage => _currentPage;

  String? get error => _error;

  Future<void> initialize() async {
    _isInitializing = true;
    _error = null;

    notifyListeners();

    try {
      _isCompleted = await _preferencesService.isOnboardingCompleted();
    } catch (_) {
      _error = 'No fue posible cargar las preferencias.';
    } finally {
      _isInitializing = false;

      notifyListeners();
    }
  }

  void setPage(int page) {
    if (_currentPage == page) {
      return;
    }

    _currentPage = page;

    notifyListeners();
  }

  Future<bool> complete() async {
    if (_isLoading) {
      return false;
    }

    _isLoading = true;
    _error = null;

    notifyListeners();

    try {
      await _preferencesService.completeOnboarding();

      _isCompleted = true;

      return true;
    } catch (_) {
      _error = 'No fue posible guardar las preferencias.';

      return false;
    } finally {
      _isLoading = false;

      notifyListeners();
    }
  }
}
