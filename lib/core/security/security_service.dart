// lib/core/security/security_service.dart

import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:encrypt/encrypt.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecurityService {
  static const String _storageKey = 'recipe_calculator_secure_key';
  static const String _deviceIdKey = 'device_id';
  static const String _appVersionKey = 'app_version';
  static const String _lastAccessKey = 'last_access';
  
  // Session timeout in minutes
  static const int _sessionTimeoutMinutes = 15;
  
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );
  
  late final Encrypter _encrypter;
  late final IV _iv;
  
  SecurityService() {
    _initializeEncryption();
  }
  
  void _initializeEncryption() {
    // Generate a unique key for this device
    final key = _generateDeviceKey();
    _encrypter = Encrypter(AES(key));
    _iv = IV.fromSecureRandom(16);
  }
  
  Key _generateDeviceKey() {
    // Create a device-specific key based on device info
    final deviceInfo = Platform.isAndroid ? 'android' : 'ios';
    final hash = sha256.convert(utf8.encode(deviceInfo + _storageKey));
    return Key.fromBase64(base64.encode(hash.bytes));
  }
  
  // Device Registration and Management
  Future<String> getDeviceId() async {
    String? deviceId = await _secureStorage.read(key: _deviceIdKey);
    if (deviceId == null) {
      deviceId = await _generateDeviceId();
      await _secureStorage.write(key: _deviceIdKey, value: deviceId);
    }
    return deviceId;
  }
  
  Future<String> _generateDeviceId() async {
    final deviceInfo = DeviceInfoPlugin();
    String deviceIdentifier = '';
    
    if (Platform.isAndroid) {
      final androidInfo = await deviceInfo.androidInfo;
      deviceIdentifier = '${androidInfo.id}_${androidInfo.model}_${androidInfo.brand}';
    } else if (Platform.isIOS) {
      final iosInfo = await deviceInfo.iosInfo;
      deviceIdentifier = '${iosInfo.identifierForVendor}_${iosInfo.model}';
    }
    
    final hash = sha256.convert(utf8.encode(deviceIdentifier));
    return base64.encode(hash.bytes);
  }
  
  // Data Encryption/Decryption
  String encryptData(String data) {
    final encrypted = _encrypter.encrypt(data, iv: _iv);
    return encrypted.base64;
  }
  
  String decryptData(String encryptedData) {
    final encrypted = Encrypted.fromBase64(encryptedData);
    return _encrypter.decrypt(encrypted, iv: _iv);
  }
  
  // Secure PIN Storage
  Future<bool> storeSecurePin(String pin) async {
    try {
      final hashedPin = sha256.convert(utf8.encode(pin)).toString();
      await _secureStorage.write(key: 'secure_pin', value: hashedPin);
      return true;
    } catch (e) {
      print('Error storing secure PIN: $e');
      return false;
    }
  }
  
  Future<bool> verifySecurePin(String pin) async {
    try {
      final storedHash = await _secureStorage.read(key: 'secure_pin');
      if (storedHash == null) return false;
      
      final inputHash = sha256.convert(utf8.encode(pin)).toString();
      return storedHash == inputHash;
    } catch (e) {
      print('Error verifying secure PIN: $e');
      return false;
    }
  }
  
  // Session Management
  Future<void> startSession() async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await _secureStorage.write(key: _lastAccessKey, value: now.toString());
  }
  
  Future<bool> isSessionValid() async {
    final lastAccessStr = await _secureStorage.read(key: _lastAccessKey);
    if (lastAccessStr == null) return false;
    
    final lastAccess = DateTime.fromMillisecondsSinceEpoch(int.parse(lastAccessStr));
    final now = DateTime.now();
    final difference = now.difference(lastAccess);
    
    return difference.inMinutes < _sessionTimeoutMinutes;
  }
  
  Future<void> endSession() async {
    await _secureStorage.delete(key: _lastAccessKey);
  }
  
  // App Integrity and Tamper Detection
  Future<bool> isAppTampered() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final expectedVersion = await _getStoredAppVersion();
      
      if (expectedVersion == null) {
        // First run - store current version
        await _secureStorage.write(key: _appVersionKey, value: packageInfo.version);
        return false;
      }
      
      // Check if version matches
      if (packageInfo.version != expectedVersion) {
        return true; // App has been modified
      }
      
      return false;
    } catch (e) {
      print('Error checking app integrity: $e');
      return true; // Assume tampered if we can't check
    }
  }
  
  Future<String?> _getStoredAppVersion() async {
    return await _secureStorage.read(key: _appVersionKey);
  }
  
  // Debug Mode Detection
  bool isDebugMode() {
    return Platform.environment.containsKey('FLUTTER_DEBUG') ||
           Platform.environment.containsKey('DART_VM_OPTIONS');
  }
  
  // Audit Logging
  Future<void> logSecurityEvent(String event, Map<String, dynamic> details) async {
    try {
      final timestamp = DateTime.now().toIso8601String();
      final deviceId = await getDeviceId();
      
      final logEntry = {
        'timestamp': timestamp,
        'deviceId': deviceId,
        'event': event,
        'details': details,
      };
      
      // Store in secure storage
      final logs = await _getSecurityLogs();
      logs.add(logEntry);
      
      // Keep only last 100 logs
      if (logs.length > 100) {
        logs.removeRange(0, logs.length - 100);
      }
      
      await _secureStorage.write(
        key: 'security_logs',
        value: encryptData(jsonEncode(logs)),
      );
    } catch (e) {
      print('Error logging security event: $e');
    }
  }
  
  Future<List<Map<String, dynamic>>> _getSecurityLogs() async {
    try {
      final encryptedLogs = await _secureStorage.read(key: 'security_logs');
      if (encryptedLogs == null) return [];
      
      final decryptedLogs = decryptData(encryptedLogs);
      final logs = jsonDecode(decryptedLogs) as List;
      return logs.cast<Map<String, dynamic>>();
    } catch (e) {
      print('Error getting security logs: $e');
      return [];
    }
  }
  
  Future<List<Map<String, dynamic>>> getSecurityLogs() async {
    return await _getSecurityLogs();
  }
  
  // Data Backup Security
  String encryptBackupData(Map<String, dynamic> data) {
    final jsonData = jsonEncode(data);
    return encryptData(jsonData);
  }
  
  Map<String, dynamic> decryptBackupData(String encryptedData) {
    final decryptedData = decryptData(encryptedData);
    return jsonDecode(decryptedData);
  }
  
  // Clear all sensitive data
  Future<void> clearAllSensitiveData() async {
    await _secureStorage.deleteAll();
  }
  
  // Security Status Check
  Future<Map<String, dynamic>> getSecurityStatus() async {
    return {
      'deviceId': await getDeviceId(),
      'sessionValid': await isSessionValid(),
      'appTampered': await isAppTampered(),
      'debugMode': isDebugMode(),
      'hasSecurePin': await _secureStorage.containsKey(key: 'secure_pin'),
    };
  }
}


