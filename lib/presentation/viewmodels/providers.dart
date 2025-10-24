import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_first_app/data/repositories/app_database.dart';
import 'package:my_first_app/presentation/viewmodels/batch_detail_viewmodel.dart';
import 'package:my_first_app/presentation/viewmodels/batch_history_viewmodel.dart';
import 'package:my_first_app/presentation/viewmodels/confirm_apply_viewmodel.dart';
import 'package:my_first_app/presentation/viewmodels/home_viewmodel.dart';
import 'package:my_first_app/presentation/viewmodels/login_viewmodel.dart';
import 'package:my_first_app/presentation/viewmodels/new_batch_viewmodel.dart';
import 'package:my_first_app/presentation/viewmodels/settings_viewmodel.dart';
import 'package:my_first_app/presentation/views/auth_service.dart';
import 'package:my_first_app/presentation/viewmodels/master_recipe_viewmodel.dart';

// The database is provided as a singleton from main.dart
final databaseProvider = Provider<AppDatabase>((ref) {
  throw UnimplementedError(
    'Database provider must be initialized with overrideWithValue in main.dart',
  );
});

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService();
});

final loginViewModelProvider =
    StateNotifierProvider<LoginViewmodel, LoginState>((ref) {
      final authService = ref.watch(authServiceProvider);

      return LoginViewmodel(authService);
    });

final homeViewModelProvider =
    StateNotifierProvider<HomeViewModel, List<Flavor>>((ref) {
      return HomeViewModel();
    });

final newBatchViewModelProvider = StateNotifierProvider.autoDispose
    .family<NewBatchViewModel, NewBatchState, String>((ref, flavorName) {
      // Get the database from our other provider
      final database = ref.watch(databaseProvider);

      // Create the ViewModel, passing in the database and the flavorName
      return NewBatchViewModel(database, flavorName);
    });

final confirmApplyViewModelProvider =
    StateNotifierProvider.autoDispose<ConfirmApplyViewModel, ConfirmApplyState>(
      (ref) {
        final database = ref.watch(databaseProvider);
        return ConfirmApplyViewModel(database);
      },
    );

final batchHistoryViewModelProvider =
    StateNotifierProvider<BatchHistoryViewModel, BatchHistoryState>((ref) {
      final database = ref.watch(databaseProvider);
      return BatchHistoryViewModel(database);
    });

final batchDetailViewModelProvider = StateNotifierProvider.autoDispose
    .family<BatchDetailViewModel, BatchDetailState, int>((ref, batchId) {
      final database = ref.watch(databaseProvider);
      return BatchDetailViewModel(database, batchId);
    });

final settingsViewModelProvider =
    StateNotifierProvider<SettingsViewModel, SettingsState>((ref) {
      return SettingsViewModel();
    });

final masterRecipeViewModelProvider =
    StateNotifierProvider<MasterRecipeViewModel, MasterRecipeState>((ref) {
      final database = ref.watch(databaseProvider);
      return MasterRecipeViewModel(database);
    });
