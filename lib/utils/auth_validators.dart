import 'dart:convert';

class AuthValidators {
  AuthValidators._();

  static String? requiredText(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Este campo es obligatorio.';
    }

    return null;
  }

  static String? email(String? value) {
    final email = value?.trim() ?? '';

    if (email.isEmpty) {
      return 'Ingresa tu correo.';
    }

    if (email.length > 255 ||
        !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
      return 'Ingresa un correo válido.';
    }

    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Ingresa tu contraseña.';
    }

    if (utf8.encode(value).length > 72) {
      return 'La contraseña supera el límite permitido.';
    }

    return null;
  }

  static String? confirmPassword(String? value, String password) {
    final error = AuthValidators.password(value);

    if (error != null) {
      return error;
    }

    if (value != password) {
      return 'Las contraseñas no coinciden.';
    }

    return null;
  }

  static String? otp(String? value) {
    if (!RegExp(r'^[0-9]{6}$').hasMatch(value ?? '')) {
      return 'Ingresa un código de seis dígitos.';
    }

    return null;
  }
}
