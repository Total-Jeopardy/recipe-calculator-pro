import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:my_first_app/core/security/security_service.dart';

class AuthService {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  final SecurityService _securityService = SecurityService();
  
  static const String _pinKey = 'user_pin';
  static const String _defaultPin = '080709'; // Default 6-digit PIN for first-time users
  static const String _attemptsKey = 'auth_attempts';
  static const String _lockoutKey = 'auth_lockout_until';
  static const int _maxAttempts = 3;
  static const int _lockoutMinutes = 10;

  // Get stored PIN
  Future<String> getStoredPin() async {
    try {
      // Try to get PIN from secure storage first
      String? pin = await _storage.read(key: _pinKey);
      if (pin != null && pin.isNotEmpty) {
        return pin;
      }

      // Fallback to SharedPreferences (for migration or old data)
      final prefs = await SharedPreferences.getInstance();
      pin = prefs.getString(_pinKey);
      if (pin != null && pin.isNotEmpty) {
        // Migrate to secure storage
        await _storage.write(key: _pinKey, value: pin);
        await prefs.remove(_pinKey); // Remove from old storage
        return pin;
      }

      return _defaultPin;
    } catch (e) {
      print('Error getting stored PIN: $e');
      return _defaultPin;
    }
  }

  // Set up PIN
  Future<bool> setPin(String pin) async {
    try {
      // Validate PIN length (minimum 6 digits)
      if (pin.length < 6) {
        return false;
      }

      await _storage.write(key: _pinKey, value: pin);
      
      // Also store in SharedPreferences for consistency during transition
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_pinKey, pin);

      await _securityService.logSecurityEvent('pin_setup', {
        'timestamp': DateTime.now().toIso8601String(),
        'success': true,
      });
      return true;
    } catch (e) {
      print('PIN setup error: $e');
      await _securityService.logSecurityEvent('pin_setup_error', {
        'timestamp': DateTime.now().toIso8601String(),
        'error': e.toString(),
      });
      return false;
    }
  }

  // Validate PIN
  Future<bool> validatePin(String pin) async {
    try {
      // Check if user is locked out
      if (await isLockedOut()) {
        await _securityService.logSecurityEvent('auth_blocked_lockout', {
          'timestamp': DateTime.now().toIso8601String(),
        });
        return false;
      }

      final storedPin = await getStoredPin();
      final bool isValid = storedPin == pin;
      
      if (isValid) {
        await resetFailedAttempts();
        await _securityService.logSecurityEvent('pin_auth_success', {
          'timestamp': DateTime.now().toIso8601String(),
        });
      } else {
        await recordFailedAttempt();
        await _securityService.logSecurityEvent('pin_auth_failed', {
          'timestamp': DateTime.now().toIso8601String(),
          'attempts_remaining': await getRemainingAttempts(),
        });
      }
      
      return isValid;
    } catch (e) {
      print('PIN validation error: $e');
      await _securityService.logSecurityEvent('pin_auth_error', {
        'timestamp': DateTime.now().toIso8601String(),
        'error': e.toString(),
      });
      return false;
    }
  }

  // Check if PIN is set up
  Future<bool> isPinSet() async {
    try {
      final storedPin = await _storage.read(key: _pinKey);
      return storedPin != null && storedPin.isNotEmpty;
    } catch (e) {
      print('Error checking PIN setup: $e');
      return false;
    }
  }

  // Clear stored PIN (for logout/reset)
  Future<void> clearPin() async {
    try {
      await _storage.delete(key: _pinKey);
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_pinKey);
    } catch (e) {
      print('Error clearing PIN: $e');
    }
  }

  // Security enhancement methods
  Future<bool> isLockedOut() async {
    final prefs = await SharedPreferences.getInstance();
    final lockoutUntil = prefs.getInt(_lockoutKey) ?? 0;
    final now = DateTime.now().millisecondsSinceEpoch;
    return now < lockoutUntil;
  }

  Future<int> getRemainingAttempts() async {
    final prefs = await SharedPreferences.getInstance();
    final attempts = prefs.getInt(_attemptsKey) ?? 0;
    return _maxAttempts - attempts;
  }

  Future<void> recordFailedAttempt() async {
    final prefs = await SharedPreferences.getInstance();
    final attempts = prefs.getInt(_attemptsKey) ?? 0;
    final newAttempts = attempts + 1;

    if (newAttempts >= _maxAttempts) {
      // Lock out for specified minutes
      final lockoutUntil = DateTime.now()
          .add(const Duration(minutes: _lockoutMinutes))
          .millisecondsSinceEpoch;
      await prefs.setInt(_lockoutKey, lockoutUntil);
      
      await _securityService.logSecurityEvent('account_locked', {
        'timestamp': DateTime.now().toIso8601String(),
        'lockout_duration_minutes': _lockoutMinutes,
      });
    }

    await prefs.setInt(_attemptsKey, newAttempts);
  }

  Future<void> resetFailedAttempts() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_attemptsKey);
    await prefs.remove(_lockoutKey);
  }

  Future<bool> changePin(String oldPin, String newPin) async {
    // Validate old PIN first
    if (!await validatePin(oldPin)) {
      return false;
    }

    // Validate new PIN length (minimum 6 digits)
    if (newPin.length < 6) {
      return false;
    }

    // Set new PIN
    final success = await setPin(newPin);
    if (success) {
      await resetFailedAttempts(); // Reset attempts on successful PIN change
    }
    return success;
  }
}