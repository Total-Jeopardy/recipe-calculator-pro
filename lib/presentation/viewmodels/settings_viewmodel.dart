import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:my_first_app/presentation/views/auth_service.dart';

class SettingsState {
  final double alpha;
  final double maxDeviationCap;
  final bool useMilliliters; // true for ml, false for liters
  final bool autoBackupEnabled;
  final String? error;
  final bool isLoading;

  SettingsState({
    this.alpha = 0.1, // Default alpha value
    this.maxDeviationCap = 10.0, // Default max deviation cap in percentage
    this.useMilliliters = false, // Default to Liters
    this.autoBackupEnabled = false,
    this.error,

    this.isLoading = false,
  });

  SettingsState copyWith({
    double? alpha,
    double? maxDeviationCap,
    bool? useMilliliters,
    bool? autoBackupEnabled,
    String? error,
    bool? isLoading,
  }) {
    return SettingsState(
      alpha: alpha ?? this.alpha,
      maxDeviationCap: maxDeviationCap ?? this.maxDeviationCap,
      useMilliliters: useMilliliters ?? this.useMilliliters,
      autoBackupEnabled: autoBackupEnabled ?? this.autoBackupEnabled,
      error: error,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class SettingsViewModel extends StateNotifier<SettingsState> {
  final AuthService _authService = AuthService();
  
  SettingsViewModel() : super(SettingsState()) {
    _loadSettings();
  }

  static const String _alphaKey = 'settings_alpha';
  static const String _maxDeviationCapKey = 'settings_max_deviation_cap';
  static const String _useMillilitersKey = 'settings_use_milliliters';
  static const String _autoBackupEnabledKey = 'settings_auto_backup_enabled';

  Future<void> _loadSettings() async {
    state = state.copyWith(isLoading: true);
    try {
      final prefs = await SharedPreferences.getInstance();
      state = state.copyWith(
        alpha: prefs.getDouble(_alphaKey) ?? state.alpha,
        maxDeviationCap:
            prefs.getDouble(_maxDeviationCapKey) ?? state.maxDeviationCap,
        useMilliliters:
            prefs.getBool(_useMillilitersKey) ?? state.useMilliliters,
        autoBackupEnabled:
            prefs.getBool(_autoBackupEnabledKey) ?? state.autoBackupEnabled,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        error: "Failed to load settings: $e",
        isLoading: false,
      );
    }
  }

  Future<void> _saveSetting<T>(String key, T value) async {
    final prefs = await SharedPreferences.getInstance();
    if (value is double) {
      await prefs.setDouble(key, value);
    } else if (value is bool) {
      await prefs.setBool(key, value);
    }
    // Add other types if needed
  }

  void setAlpha(double value) {
    state = state.copyWith(alpha: value);
    _saveSetting(_alphaKey, value);
  }

  void setMaxDeviationCap(double value) {
    state = state.copyWith(maxDeviationCap: value);
    _saveSetting(_maxDeviationCapKey, value);
  }

  void toggleUseMilliliters(bool value) {
    state = state.copyWith(useMilliliters: value);
    _saveSetting(_useMillilitersKey, value);
  }

  void toggleAutoBackup(bool value) {
    state = state.copyWith(autoBackupEnabled: value);
    _saveSetting(_autoBackupEnabledKey, value);
  }

  Future<bool> updatePin(String oldPin, String newPin) async {
    try {
      state = state.copyWith(isLoading: true);
      final success = await _authService.changePin(oldPin, newPin);
      state = state.copyWith(isLoading: false);
      return success;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: "Failed to update PIN: $e",
      );
      return false;
    }
  }
}
