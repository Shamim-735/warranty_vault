import 'package:flutter/foundation.dart';
import 'package:local_auth/local_auth.dart';

class BiometricAuthResult {
  final bool authenticated;
  final String? message;

  const BiometricAuthResult({
    required this.authenticated,
    this.message,
  });
}

/// Cross-platform fingerprint & biometric authentication service.
/// Uses `local_auth` 3.x on Android, iOS, macOS, and Windows; safely stubs on Web.
class BiometricAuthService {
  static final LocalAuthentication _auth = LocalAuthentication();

  static Future<bool> isSupported() async {
    if (kIsWeb) return false;
    try {
      final canCheck = await _auth.canCheckBiometrics;
      final deviceSupported = await _auth.isDeviceSupported();
      return canCheck || deviceSupported;
    } catch (_) {
      return false;
    }
  }

  static Future<BiometricAuthResult> authenticate({
    String reason = 'Verify your fingerprint to unlock WarrantyVault',
  }) async {
    if (kIsWeb) {
      return const BiometricAuthResult(
        authenticated: false,
        message: 'Fingerprint lock is supported on Android and iOS devices.',
      );
    }
    try {
      final supported = await isSupported();
      if (!supported) {
        return const BiometricAuthResult(
          authenticated: false,
          message: 'No fingerprint or device screen lock is set up on this device.',
        );
      }

      final didAuth = await _auth.authenticate(
        localizedReason: reason,
        persistAcrossBackgrounding: true,
      );
      return BiometricAuthResult(
        authenticated: didAuth,
        message: didAuth ? null : 'Authentication cancelled.',
      );
    } on LocalAuthException catch (e) {
      final msg = switch (e.code) {
        LocalAuthExceptionCode.noBiometricHardware =>
          'No fingerprint sensor detected on this device.',
        LocalAuthExceptionCode.noBiometricsEnrolled =>
          'No fingerprint enrolled. Add one in Android Settings first.',
        LocalAuthExceptionCode.temporaryLockout ||
        LocalAuthExceptionCode.biometricLockout =>
          'Too many failed attempts. Try again shortly.',
        LocalAuthExceptionCode.userCanceled ||
        LocalAuthExceptionCode.systemCanceled =>
          'Authentication cancelled.',
        _ => e.description ?? 'Could not verify fingerprint.',
      };
      return BiometricAuthResult(authenticated: false, message: msg);
    } catch (_) {
      return const BiometricAuthResult(
        authenticated: false,
        message: 'Fingerprint authentication failed. Please try again.',
      );
    }
  }
}
