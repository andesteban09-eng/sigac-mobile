class OtpChallenge {
  final String challengeId;
  final String? token;
  final DateTime expiresAt;
  final int resendAfterSeconds;

  const OtpChallenge({
    required this.challengeId,
    required this.token,
    required this.expiresAt,
    required this.resendAfterSeconds,
  });

  factory OtpChallenge.fromJson(Map<String, dynamic> json, {String? tokenKey}) {
    final challengeId = json['challenge_id'] as String;
    final token = tokenKey == null ? null : json[tokenKey] as String;

    final expiresAt = DateTime.parse(json['expires_at'] as String);

    final resendAfterSeconds = json['resend_after_seconds'] as int;

    if (challengeId.isEmpty ||
        (tokenKey != null &&
            (token == null || !RegExp(r'^[a-f0-9]{64}$').hasMatch(token))) ||
        resendAfterSeconds < 0) {
      throw const FormatException('Desafío OTP inválido.');
    }

    return OtpChallenge(
      challengeId: challengeId,
      token: token,
      expiresAt: expiresAt,
      resendAfterSeconds: resendAfterSeconds,
    );
  }

  bool get isExpired => !DateTime.now().isBefore(expiresAt);

  Duration get remainingTime {
    final remaining = expiresAt.difference(DateTime.now());

    return remaining.isNegative ? Duration.zero : remaining;
  }

  Map<String, dynamic> binding({String? tokenKey}) {
    final bindingToken = token;

    if (tokenKey != null &&
        (bindingToken == null ||
            !RegExp(r'^[a-f0-9]{64}$').hasMatch(bindingToken))) {
      throw const FormatException('El desafío no contiene un token válido.');
    }

    if (tokenKey == null && bindingToken != null) {
      throw const FormatException(
        'El desafío requiere un token de vinculación.',
      );
    }

    return {'challenge_id': challengeId, ?tokenKey: bindingToken};
  }
}
