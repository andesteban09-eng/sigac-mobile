import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/api_exception.dart';
import '../models/otp_challenge.dart';

abstract class OtpController extends ChangeNotifier {
  OtpChallenge? _challenge;

  String? _error;
  Map<String, dynamic> _errors = {};

  bool _isLoading = false;
  bool _disposed = false;

  DateTime? _resendAvailableAt;
  Timer? _timer;

  int? _statusCode;
  String? _errorCode;

  OtpChallenge? get challenge => _challenge;

  String? get error => _error;

  Map<String, dynamic> get errors => Map.unmodifiable(_errors);

  bool get isLoading => _isLoading;

  @protected
  bool get isDisposed => _disposed;

  int get remainingSeconds => _secondsRemaining(_challenge?.expiresAt);

  int get resendRemainingSeconds => _secondsRemaining(_resendAvailableAt);

  bool get hasValidChallenge => _challenge != null && !_challenge!.isExpired;

  int? get statusCode => _statusCode;

  String? get errorCode => _errorCode;

  bool get resendAvailable =>
      !_disposed && !_isLoading && resendRemainingSeconds == 0;

  String? fieldError(String field) {
    final messages = _errors[field];

    if (messages is List && messages.isNotEmpty) {
      return messages.first.toString();
    }

    return messages is String ? messages : null;
  }

  int _secondsRemaining(DateTime? deadline) {
    if (deadline == null) {
      return 0;
    }

    final remaining = deadline.difference(DateTime.now());

    return remaining.isNegative ? 0 : (remaining.inMilliseconds / 1000).ceil();
  }

  @protected
  void acceptChallenge(OtpChallenge challenge) {
    _challenge = challenge;

    _resendAvailableAt = DateTime.now().add(
      Duration(seconds: challenge.resendAfterSeconds),
    );

    _startTimer();
  }

  @protected
  void clearChallenge() {
    _timer?.cancel();
    _timer = null;

    _challenge = null;
    _resendAvailableAt = null;
  }

  @protected
  void markRequestUncertain({Duration cooldown = const Duration(seconds: 60)}) {
    clearChallenge();

    _resendAvailableAt = DateTime.now().add(cooldown);

    setError(
      'No pudimos confirmar el envío del código. '
      'Espera antes de solicitar uno nuevo.',
    );

    _startTimer();
  }

  @protected
  void setError(String message) {
    _error = message;
    _errors = {};
  }

  @protected
  bool isUncertain(ApiException exception) {
    return exception.statusCode >= 500 ||
        exception.statusCode == 408 ||
        exception.code == 'INVALID_RESPONSE' ||
        (exception.statusCode >= 200 && exception.statusCode < 300);
  }

  @protected
  Future<bool> executeOperation({
    required Future<void> Function() operation,
    required VoidCallback onUncertain,
  }) async {
    if (_disposed || _isLoading) {
      return false;
    }

    _error = null;
    _errors = {};
    _statusCode = null;
    _errorCode = null;
    _isLoading = true;

    notifySafely();

    try {
      await operation();

      return !_disposed;
    } on ApiException catch (exception) {
      if (!_disposed) {
        _error = exception.message;
        _errors = exception.errors ?? {};
        _statusCode = exception.statusCode;
        _errorCode = exception.code;

        if (isUncertain(exception)) {
          onUncertain();
        }
      }
    } catch (_) {
      if (!_disposed) {
        onUncertain();
      }
    } finally {
      if (!_disposed) {
        _isLoading = false;

        notifySafely();
      }
    }

    return false;
  }

  void _startTimer() {
    _timer?.cancel();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_disposed) {
        timer.cancel();
        return;
      }

      if (remainingSeconds == 0 && resendRemainingSeconds == 0) {
        timer.cancel();
        _timer = null;
      }

      notifySafely();
    });
  }

  @protected
  @protected
  void clearOtpState() {
    clearChallenge();

    _error = null;
    _errors = {};
    _statusCode = null;
    _errorCode = null;
  }

  void clearError() {
    if (_disposed || _isLoading) {
      return;
    }

    if (_error == null &&
        _errors.isEmpty &&
        _statusCode == null &&
        _errorCode == null) {
      return;
    }

    _error = null;
    _errors = {};
    _statusCode = null;
    _errorCode = null;

    notifySafely();
  }

  @protected
  void notifySafely() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;

    clearOtpState();

    super.dispose();
  }
}
