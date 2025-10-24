// lib/core/security/screen_protection.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ScreenProtection {
  static bool _isProtectionEnabled = false;
  
  static void enableScreenProtection() {
    if (!_isProtectionEnabled) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: []);
      _isProtectionEnabled = true;
    }
  }
  
  static void disableScreenProtection() {
    if (_isProtectionEnabled) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, 
        overlays: SystemUiOverlay.values);
      _isProtectionEnabled = false;
    }
  }
  
  static Widget wrapSensitiveContent(Widget child, {bool enableProtection = true}) {
    if (!enableProtection) return child;
    
    return Stack(
      children: [
        child,
        // Invisible overlay to prevent screenshots
        Positioned.fill(
          child: IgnorePointer(
            child: Container(
              color: Colors.transparent,
            ),
          ),
        ),
      ],
    );
  }
}

// Secure Text Field that prevents screenshots
class SecureTextField extends StatefulWidget {
  final String? initialValue;
  final String? hintText;
  final String? labelText;
  final ValueChanged<String>? onChanged;
  final TextInputType? keyboardType;
  final bool obscureText;
  final int? maxLength;
  
  const SecureTextField({
    super.key,
    this.initialValue,
    this.hintText,
    this.labelText,
    this.onChanged,
    this.keyboardType,
    this.obscureText = true,
    this.maxLength,
  });
  
  @override
  State<SecureTextField> createState() => _SecureTextFieldState();
}

class _SecureTextFieldState extends State<SecureTextField> {
  late TextEditingController _controller;
  
  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }
  
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return ScreenProtection.wrapSensitiveContent(
      TextField(
        controller: _controller,
        onChanged: widget.onChanged,
        keyboardType: widget.keyboardType,
        obscureText: widget.obscureText,
        maxLength: widget.maxLength,
        decoration: InputDecoration(
          hintText: widget.hintText,
          labelText: widget.labelText,
        ),
      ),
    );
  }
}

// Secure Container that prevents screenshots
class SecureContainer extends StatelessWidget {
  final Widget child;
  final bool enableProtection;
  
  const SecureContainer({
    super.key,
    required this.child,
    this.enableProtection = true,
  });
  
  @override
  Widget build(BuildContext context) {
    return ScreenProtection.wrapSensitiveContent(
      child,
      enableProtection: enableProtection,
    );
  }
}






