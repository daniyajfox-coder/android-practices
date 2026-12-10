import 'package:flutter/foundation.dart';
import 'package:local_auth/local_auth.dart';

class AuthService {
  final LocalAuthentication _authentication = LocalAuthentication();

  Future<bool> authenticate() async {
    if (kIsWeb) {
      return false;
    }

    try {
      return await _authentication.authenticate(
        localizedReason: 'Подтвердите личность',
      );
    } on LocalAuthException {
      return false;
    } catch (_) {
      return false;
    }
  }
}
