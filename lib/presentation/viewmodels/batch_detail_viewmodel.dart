// lib/presentation/viewmodels/batch_detail_viewmodel.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_first_app/data/repositories/app_database.dart';

class BatchDetailState {
  final bool isLoading;
  final Batche? batch; // Changed from Batch to Batche (database entity)
  final Recipe? masterRecipe;
  final Map<String, double> calculatedVolumes;
  final Map<String, double> adjustedVolumes;
  final Map<String, double> deviations;
  final String? error;

  BatchDetailState({
    this.isLoading = true,
    this.batch,
    this.masterRecipe,
    this.calculatedVolumes = const {},
    this.adjustedVolumes = const {},
    this.deviations = const {},
    this.error,
  });

  BatchDetailState copyWith({
    bool? isLoading,
    Batche? batch,
    Recipe? masterRecipe,
    Map<String, double>? calculatedVolumes,
    Map<String, double>? adjustedVolumes,
    Map<String, double>? deviations,
    String? error,
  }) {
    return BatchDetailState(
      isLoading: isLoading ?? this.isLoading,
      batch: batch ?? this.batch,
      masterRecipe: masterRecipe ?? this.masterRecipe,
      calculatedVolumes: calculatedVolumes ?? this.calculatedVolumes,
      adjustedVolumes: adjustedVolumes ?? this.adjustedVolumes,
      deviations: deviations ?? this.deviations,
      error: error,
    );
  }
}

class BatchDetailViewModel extends StateNotifier<BatchDetailState> {
  final AppDatabase _database;
  final int _batchId;

  BatchDetailViewModel(this._database, this._batchId)
    : super(BatchDetailState()) {
    _loadBatchDetails();
  }

  Future<void> _loadBatchDetails() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      // Load batch directly from database
      final batch = await _database.getBatchById(_batchId);
      if (batch == null) {
        state = state.copyWith(isLoading: false, error: "Batch not found.");
        return;
      }

      // Load the master recipe
      final masterRecipe = await _database.getRecipeByFlavor(batch.flavorName);
      if (masterRecipe == null) {
        state = state.copyWith(
          isLoading: false,
          error: "Master recipe not found for this flavor.",
        );
        return;
      }

      // Calculate volumes based on current master recipe
      final calculated = _calculateVolumes(
        batch.mainFruitVolume,
        masterRecipe.ratios,
      );

      // Get adjusted volumes from the batch
      final adjusted = Map<String, double>.from(batch.volumesUsed);

      // Calculate deviations
      final deviations = _calculateDeviations(calculated, adjusted);

      state = state.copyWith(
        isLoading: false,
        batch: batch,
        masterRecipe: masterRecipe,
        calculatedVolumes: calculated,
        adjustedVolumes: adjusted,
        deviations: deviations,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: "Failed to load batch details: $e",
      );
    }
  }

  Map<String, double> _calculateVolumes(
    double mainVolume,
    Map<String, double> ratios,
  ) {
    final volumes = <String, double>{};
    for (final fruit in ratios.keys) {
      final ratio = ratios[fruit];
      if (ratio != null && ratio.isFinite) {
        volumes[fruit] = mainVolume * ratio;
      } else {
        volumes[fruit] = 0.0;
      }
    }
    return volumes;
  }

  Map<String, double> _calculateDeviations(
    Map<String, double> calculated,
    Map<String, double> adjusted,
  ) {
    final deviations = <String, double>{};
    for (final fruit in calculated.keys) {
      final calc = calculated[fruit] ?? 0.0;
      final adj =
          adjusted[fruit] ?? calc; // Use calculated if adjusted not found

      if (calc == 0.0) {
        deviations[fruit] = adj == 0.0 ? 0.0 : 100.0;
      } else {
        deviations[fruit] = ((adj - calc) / calc) * 100;
      }
    }
    return deviations;
  }

  Future<bool> deleteBatch() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      if (state.batch != null) {
        await _database.deleteBatch(state.batch!.id);
        return true;
      }
      return false;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: "Failed to delete batch: $e",
      );
      return false;
    }
  }
}
