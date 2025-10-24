// lib/core/security/session_manager.dart

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:my_first_app/core/security/security_service.dart';
import 'package:my_first_app/presentation/views/screens/login_view.dart';

class SessionManager {
  static final SessionManager _instance = SessionManager._internal();
  factory SessionManager() => _instance;
  SessionManager._internal();
  
  final SecurityService _securityService = SecurityService();
  bool _isInitialized = false;
  
  // Session timeout duration
  static const Duration _sessionTimeout = Duration(minutes: 15);
  static const Duration _warningTimeout = Duration(minutes: 12);
  
  Timer? _sessionTimer;
  Timer? _warningTimer;
  BuildContext? _currentContext;
  
  Future<void> initialize(BuildContext context) async {
    if (_isInitialized) return;
    
    _currentContext = context;
    _isInitialized = true;
    
    // Check if session is valid
    if (!await _securityService.isSessionValid()) {
      await _logout(context);
      return;
    }
    
    // Start session monitoring
    await _startSessionMonitoring();
  }
  
  Future<void> _startSessionMonitoring() async {
    await _securityService.startSession();
    
    // Set warning timer
    _warningTimer = Timer(_warningTimeout, () {
      _showSessionWarning();
    });
    
    // Set session timeout
    _sessionTimer = Timer(_sessionTimeout, () {
      _forceLogout();
    });
  }
  
  void _showSessionWarning() {
    if (_currentContext == null) return;
    
    showDialog(
      context: _currentContext!,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text("Session Expiring"),
        content: const Text(
          "Your session will expire in 3 minutes. Would you like to extend it?",
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _forceLogout();
            },
            child: const Text("Logout"),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _extendSession();
            },
            child: const Text("Extend Session"),
          ),
        ],
      ),
    );
  }
  
  void _extendSession() {
    _sessionTimer?.cancel();
    _warningTimer?.cancel();
    _startSessionMonitoring();
  }
  
  Future<void> _forceLogout() async {
    if (_currentContext == null) return;
    
    await _logout(_currentContext!);
  }
  
  Future<void> _logout(BuildContext context) async {
    await _securityService.endSession();
    _sessionTimer?.cancel();
    _warningTimer?.cancel();
    
    if (context.mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginView()),
        (route) => false,
      );
    }
  }
  
  // Public methods
  void userActivity() {
    // Reset timers on user activity
    _sessionTimer?.cancel();
    _warningTimer?.cancel();
    _startSessionMonitoring();
  }
  
  Future<void> manualLogout(BuildContext context) async {
    await _securityService.logSecurityEvent('manual_logout', {
      'timestamp': DateTime.now().toIso8601String(),
    });
    await _logout(context);
  }
  
  void dispose() {
    _sessionTimer?.cancel();
    _warningTimer?.cancel();
    _currentContext = null;
    _isInitialized = false;
  }
}


