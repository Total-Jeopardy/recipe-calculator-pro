import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_first_app/presentation/views/auth_service.dart';

class LoginState {
  LoginState({
    this.isLoading = false,
    this.errorMessage,
    this.isLockedOut = false,
    this.remainingAttempts = 5,
  });

  final bool isLoading;
  final bool isLockedOut;
  final int remainingAttempts;
  final String? errorMessage;

  LoginState copyWith({
    bool? isLoading,
    bool? isLockedOut,
    int? remainingAttempts,
    String? errorMessage,
  }) {
    return LoginState(
      // This logic allows 'errorMessage' to be set to null
      errorMessage: errorMessage,
      isLoading: isLoading ?? this.isLoading,
      isLockedOut: isLockedOut ?? this.isLockedOut,
      remainingAttempts: remainingAttempts ?? this.remainingAttempts,
    );
  }
}

class LoginViewmodel extends StateNotifier<LoginState> {
  final AuthService _authService;
  LoginViewmodel(this._authService) : super(LoginState()) {
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    final bool isLocked = await _authService.isLockedOut();
    final int attempts = await _authService.getRemainingAttempts();

    state = state.copyWith(
      isLockedOut: isLocked,
      remainingAttempts: attempts,
    );
  }

  /// Clears the error message from the state.
  void clearErrorMessage() {
    state = state.copyWith(errorMessage: null);
  }

  Future<bool> authenticateWithPin(String pin) async {
    // Check if locked out
    if (await _authService.isLockedOut()) {
      state = state.copyWith(
        errorMessage: "Too many failed attempts. Please wait before trying again.",
      );
      return false;
    }

    state = state.copyWith(isLoading: true, errorMessage: null);

    await Future.delayed(const Duration(milliseconds: 500));

    // Check against stored PIN
    final bool didAuthenticate = await _authService.validatePin(pin);

    if (didAuthenticate) {
      await _authService.resetFailedAttempts();
      await _checkAuthStatus(); // Update remaining attempts
      state = state.copyWith(isLoading: false);
      return true;
    } else {
      await _checkAuthStatus(); // Update remaining attempts
      
      final remaining = await _authService.getRemainingAttempts();
      final isLocked = await _authService.isLockedOut();
      
      String errorMsg = "Invalid PIN. Please try again.";
      if (isLocked) {
        errorMsg = "Too many failed attempts. Please wait 10 minutes before trying again.";
      } else if (remaining <= 2) {
        errorMsg = "Invalid PIN. $remaining attempts remaining.";
      }
      
      state = state.copyWith(
        isLoading: false,
        errorMessage: errorMsg,
        isLockedOut: isLocked,
        remainingAttempts: remaining,
      );
      return false;
    }
  }

  Future<void> refreshAuthStatus() async {
    await _checkAuthStatus();
  }
}