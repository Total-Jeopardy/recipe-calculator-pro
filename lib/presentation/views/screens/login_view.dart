import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_first_app/core/constants/constants.dart';
import 'package:my_first_app/presentation/viewmodels/providers.dart';
import 'package:my_first_app/presentation/views/screens/home_view.dart'; // For navigation
import 'package:my_first_app/core/security/session_manager.dart';

class LoginView extends ConsumerStatefulWidget {
  const LoginView({super.key});

  @override
  ConsumerState<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends ConsumerState<LoginView> {
  String _pin = "";
  // 1. CORRECTED PIN LENGTH - Increased to 6 digits for better security
  final int _pinLength = 6;

  // --- LOGIC HANDLERS ---

  void _onNumberPressed(String value) async {
    final state = ref.read(loginViewModelProvider);
    if (state.isLoading) return;

    if (state.errorMessage != null) {
      setState(() {
        _pin = "";
      });
      // Clear the error in the viewmodel
      ref.read(loginViewModelProvider.notifier).clearErrorMessage();
    }

    // Add digit to PIN
    setState(() {
      _pin += value;
    });

    // Only trigger authentication when PIN is complete (6 digits)
    if (_pin.length == _pinLength) {
      _submitPin();
    }
  }

  void _onBackspacePressed() {
    final state = ref.read(loginViewModelProvider);
    if (state.isLoading || _pin.isEmpty) return;

    if (state.errorMessage != null) {
      setState(() {
        _pin = "";
      });
      ref.read(loginViewModelProvider.notifier).clearErrorMessage();
    } else {
      setState(() {
        _pin = _pin.substring(0, _pin.length - 1);
      });
    }
  }

  // Biometric authentication removed - using PIN only

  void _submitPin() async {
    final success = await ref
        .read(loginViewModelProvider.notifier)
        .authenticateWithPin(_pin);

    if (success && mounted) {
      _navigateToHome();
    } else {
      // Failed: Clear the PIN from state
      setState(() {
        _pin = "";
      });
    }
  }

  void _navigateToHome() async {
    // Initialize session manager after successful login
    await SessionManager().initialize(context);
    
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (_) => const HomeView()));
  }

  // --- UI BUILDERS ---

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(loginViewModelProvider);
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    final keypadButtonColor = isDark
        ? kDarkButtonRecalculate
        : kPrimaryColor.withValues(alpha: 0.1);
    final keypadContentColor = isDark
        ? kDarkTextColor
        : kLightTextColor.withValues(alpha: 0.7);

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          // Make the layout responsive based on screen height
          final isSmallScreen = constraints.maxHeight < 600;
          final horizontalPadding = constraints.maxWidth < 400 ? kDefaultPadding : kDefaultPadding * 2;
          
          return Stack(
            children: [
              SafeArea(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight - MediaQuery.of(context).padding.top - MediaQuery.of(context).padding.bottom,
                    ),
                    child: IntrinsicHeight(
                      child: Column(
                        children: [
                          if (!isSmallScreen) const Spacer(flex: 1),
                          // App Logo/Icon
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: [kPrimaryColor, kPrimaryColor.withValues(alpha: 0.7)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: kPrimaryColor.withValues(alpha: 0.3),
                                  blurRadius: 20,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.calculate,
                              color: Colors.white,
                              size: 40,
                            ),
                          ),
                          SizedBox(height: isSmallScreen ? 16 : 24),
                          // App Title
                          Text(
                            "Recipe Calculator Pro",
                            style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: kPrimaryColor,
                              letterSpacing: 1.2,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: isSmallScreen ? 4 : 8),
                          Text(
                            "Professional Recipe Management",
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: Theme.of(context).textTheme.bodySmall?.color,
                              fontWeight: FontWeight.w500,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: isSmallScreen ? 8 : 12),
                          Text(
                            "Enter your PIN to continue",
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context).textTheme.bodySmall?.color,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: isSmallScreen ? 16 : 32),
                          // PIN Dots
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(_pinLength, (index) {
                              return _PinDot(isActive: index < _pin.length);
                            }),
                          ),
                          SizedBox(height: isSmallScreen ? 12 : 20),
                          // Error Message
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            height: state.errorMessage != null ? 20 : 0,
                            child: Text(
                              state.errorMessage ?? "",
                              style: const TextStyle(color: kRedError),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          // Security Status
                          if (state.isLockedOut) ...[
                            SizedBox(height: isSmallScreen ? 4 : 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                color: kRedError.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: kRedError.withValues(alpha: 0.3)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.lock_outline, color: kRedError, size: 16),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      "Account temporarily locked",
                                      style: TextStyle(color: kRedError, fontSize: 12),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ] else if (state.remainingAttempts < 5) ...[
                            SizedBox(height: isSmallScreen ? 4 : 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.orange.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.warning_outlined, color: Colors.orange, size: 16),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      "${state.remainingAttempts} attempts remaining",
                                      style: TextStyle(color: Colors.orange, fontSize: 12),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          SizedBox(height: isSmallScreen ? 12 : 20),
                          // Keypad
                          _buildKeypad(
                            keypadButtonColor,
                            keypadContentColor,
                            constraints.maxWidth,
                          ),
                          if (!isSmallScreen) const Spacer(flex: 1),
                          // "Need Help?" Button
                          TextButton(
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text("Default PIN: 123456. You can change this in settings after logging in."),
                                  duration: Duration(seconds: 4),
                                ),
                              );
                            },
                            child: Text(
                              "Need Help?",
                              style: TextStyle(
                                color: isDark ? kPrimaryColor : kPrimaryColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          SizedBox(height: isSmallScreen ? 8 : 20),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              if (state.isLoading)
                Positioned.fill(
                  child: Container(
                    color: Colors.black.withValues(alpha: 0.5),
                    child: const Center(
                      child: CircularProgressIndicator(color: kPrimaryColor),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildKeypad(Color bgColor, Color fgColor, double screenWidth) {
    // Calculate button size based on screen width
    final buttonSize = screenWidth < 400 ? 65.0 : 75.0;
    final buttonSpacing = screenWidth < 400 ? 16.0 : 24.0;
    
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _KeypadButton(
              text: "1",
              onPressed: () => _onNumberPressed("1"),
              bgColor: bgColor,
              fgColor: fgColor,
              size: buttonSize,
            ),
            _KeypadButton(
              text: "2",
              onPressed: () => _onNumberPressed("2"),
              bgColor: bgColor,
              fgColor: fgColor,
              size: buttonSize,
            ),
            _KeypadButton(
              text: "3",
              onPressed: () => _onNumberPressed("3"),
              bgColor: bgColor,
              fgColor: fgColor,
              size: buttonSize,
            ),
          ],
        ),
        SizedBox(height: buttonSpacing),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _KeypadButton(
              text: "4",
              onPressed: () => _onNumberPressed("4"),
              bgColor: bgColor,
              fgColor: fgColor,
              size: buttonSize,
            ),
            _KeypadButton(
              text: "5",
              onPressed: () => _onNumberPressed("5"),
              bgColor: bgColor,
              fgColor: fgColor,
              size: buttonSize,
            ),
            _KeypadButton(
              text: "6",
              onPressed: () => _onNumberPressed("6"),
              bgColor: bgColor,
              fgColor: fgColor,
              size: buttonSize,
            ),
          ],
        ),
        SizedBox(height: buttonSpacing),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _KeypadButton(
              text: "7",
              onPressed: () => _onNumberPressed("7"),
              bgColor: bgColor,
              fgColor: fgColor,
              size: buttonSize,
            ),
            _KeypadButton(
              text: "8",
              onPressed: () => _onNumberPressed("8"),
              bgColor: bgColor,
              fgColor: fgColor,
              size: buttonSize,
            ),
            _KeypadButton(
              text: "9",
              onPressed: () => _onNumberPressed("9"),
              bgColor: bgColor,
              fgColor: fgColor,
              size: buttonSize,
            ),
          ],
        ),
        SizedBox(height: buttonSpacing),
        // Last row with 0 and backspace - properly centered
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            // Empty space for balance
            SizedBox(width: buttonSize),
            // 0 Button (centered)
            _KeypadButton(
              text: "0",
              onPressed: () => _onNumberPressed("0"),
              bgColor: bgColor,
              fgColor: fgColor,
              size: buttonSize,
            ),
            // Backspace Button
            _KeypadButton(
              icon: Icons.backspace_outlined,
              onPressed: _onBackspacePressed,
              bgColor: bgColor,
              fgColor: fgColor,
              size: buttonSize,
            ),
          ],
        ),
      ],
    );
  }
}

/// A reusable circular button for the keypad
class _KeypadButton extends StatelessWidget {
  const _KeypadButton({
    this.text,
    this.icon,
    required this.onPressed,
    required this.bgColor,
    required this.fgColor,
    this.isVisible = true,
    this.size = 72.0,
  });

  final String? text;
  final IconData? icon;
  final VoidCallback onPressed;
  final Color bgColor;
  final Color fgColor;
  final bool isVisible;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Visibility(
      visible: isVisible,
      maintainSize: true,
      maintainAnimation: true,
      maintainState: true,
      child: SizedBox(
        width: size,
        height: size,
        child: Material(
          color: bgColor,
          shape: const CircleBorder(),
          child: InkWell(
            onTap: onPressed,
            customBorder: const CircleBorder(),
            child: Center(
              child: text != null
                  ? Text(
                      text!,
                      style: TextStyle(
                        fontSize: size * 0.4, // Responsive font size
                        fontWeight: FontWeight.w600,
                        color: fgColor,
                      ),
                    )
                  : Icon(icon, size: size * 0.4, color: fgColor),
            ),
          ),
        ),
      ),
    );
  }
}

/// A single animated dot for the PIN indicator
class _PinDot extends StatelessWidget {
  const _PinDot({required this.isActive});

  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.symmetric(horizontal: 6),
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isActive
            ? kPrimaryColor
            : (isDark ? Colors.white : Colors.black).withValues(alpha: 0.2),
        border: isActive
            ? null
            : Border.all(
                color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.3),
                width: 1.5,
              ),
      ),
    );
  }
}