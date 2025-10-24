import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart';
import 'package:my_first_app/data/repositories/app_database.dart';
import 'package:my_first_app/presentation/viewmodels/new_batch_viewmodel.dart';
import 'package:shared_preferences/shared_preferences.dart';

// 1. --- DEFINE THE STATE ---
class ConfirmApplyState {
  final bool isLoading;
  final String? error;

  ConfirmApplyState({this.isLoading = false, this.error});

  ConfirmApplyState copyWith({bool? isLoading, String? error}) {
    return ConfirmApplyState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

// 2. --- DEFINE THE VIEWMODEL ---
class ConfirmApplyViewModel extends StateNotifier<ConfirmApplyState> {
  final AppDatabase _database;

  ConfirmApplyViewModel(this._database) : super(ConfirmApplyState());

  // This is the main function for this screen
  Future<bool> saveBatch({
    required NewBatchState batchToSave,
    required bool applyToMaster,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      // Use the default 'BatchesCompanion' constructor, NOT '.insert'
      // This allows us to set values for columns that have defaults.
      final newBatch = BatchesCompanion(
        // Wrap ALL values in the 'Value()' class
        flavorName: Value(batchToSave.flavorName),
        mainFruitVolume: Value(batchToSave.mainFruitVolume),
        volumesUsed: Value(batchToSave.sweetenerVolumes),
        wasAppliedToMaster: Value(applyToMaster),
        date: Value(DateTime.now()), // Set the date to now
      );

      // Save the batch to the database
      final batchId = await _database.insertBatch(newBatch);

      // If the toggle was on, apply the changes to the master formula
      if (applyToMaster) {
        // Get the 'alpha' value from settings
        final prefs = await SharedPreferences.getInstance();
        final alpha = prefs.getDouble('settings_alpha') ?? 0.1; // Default to 0.1

        // This is the weighted-average function you already wrote
        await _database.applyBatchToMasterFormula(batchId, alpha);
      }

      state = state.copyWith(isLoading: false);
      return true; // Success
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false; // Failure
    }
  }
}
