// lib/core/security/activity_tracker.dart

import 'package:flutter/material.dart';
import 'package:my_first_app/core/security/session_manager.dart';

class ActivityTracker extends StatefulWidget {
  final Widget child;
  
  const ActivityTracker({
    super.key,
    required this.child,
  });

  @override
  State<ActivityTracker> createState() => _ActivityTrackerState();
}

class _ActivityTrackerState extends State<ActivityTracker> {
  final SessionManager _sessionManager = SessionManager();

  @override
  void initState() {
    super.initState();
    _setupActivityTracking();
  }

  void _setupActivityTracking() {
    // Track various user activities
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _trackActivity();
      }
    });
  }

  void _trackActivity() {
    // Track scroll events
    WidgetsBinding.instance.addObserver(_ActivityObserver(_sessionManager));
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        _sessionManager.userActivity();
      },
      onPanStart: (_) {
        _sessionManager.userActivity();
      },
      child: widget.child,
    );
  }
}

class _ActivityObserver extends WidgetsBindingObserver {
  final SessionManager _sessionManager;
  
  _ActivityObserver(this._sessionManager);

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _sessionManager.userActivity();
    }
  }
}
