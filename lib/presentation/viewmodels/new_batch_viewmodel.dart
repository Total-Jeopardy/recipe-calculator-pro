// lib/viewmodels/new_batch_viewmodel.dart
// lib/viewmodels/new_batch_viewmodel.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_first_app/data/repositories/app_database.dart';

// 1. --- DEFINE THE STATE ---
class NewBatchState {
  final bool isLoading;
  final String flavorName;
  final Recipe? masterRecipe; // The recipe we load from the DB
  final double mainFruitVolume;
  final String? error; // Add error field

  // This will hold the *original* calculated volumes (read-only)
  final Map<String, double> initialSweetenerVolumes;

  // This will hold the *editable* sweetener volumes
  final Map<String, double> sweetenerVolumes;

  // Track which values have been manually adjusted by the user
  final Set<String> adjustedFruits;

  NewBatchState({
    this.isLoading = true,
    required this.flavorName,
    this.masterRecipe,
    this.mainFruitVolume = 0.0,
    this.error,
    Map<String, double>? initialSweetenerVolumes,
    Map<String, double>? sweetenerVolumes,
    Set<String>? adjustedFruits,
  }) : initialSweetenerVolumes = initialSweetenerVolumes ?? {},
       sweetenerVolumes = sweetenerVolumes ?? {},
       adjustedFruits = adjustedFruits ?? {};

  NewBatchState copyWith({
    bool? isLoading,
    Recipe? masterRecipe,
    double? mainFruitVolume,
    String? error,
    Map<String, double>? initialSweetenerVolumes,
    Map<String, double>? sweetenerVolumes,
    Set<String>? adjustedFruits,
  }) {
    return NewBatchState(
      isLoading: isLoading ?? this.isLoading,
      flavorName: flavorName, // flavorName never changes
      masterRecipe: masterRecipe ?? this.masterRecipe,
      mainFruitVolume: mainFruitVolume ?? this.mainFruitVolume,
      error: error, // error can be explicitly set to null
      initialSweetenerVolumes:
          initialSweetenerVolumes ?? this.initialSweetenerVolumes,
      sweetenerVolumes: sweetenerVolumes ?? this.sweetenerVolumes,
      adjustedFruits: adjustedFruits ?? this.adjustedFruits,
    );
  }
}

// 2. --- DEFINE THE VIEWMODEL ---
class NewBatchViewModel extends StateNotifier<NewBatchState> {
  final AppDatabase _database;

  NewBatchViewModel(this._database, String flavorName)
    : super(NewBatchState(flavorName: flavorName)) {
    _loadMasterRecipe();
  }

  // Fetches the recipe from our Drift database
  Future<void> _loadMasterRecipe() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      print('Loading recipe for flavor: ${state.flavorName}'); // Debug log
      final recipe = await _database.getRecipeByFlavor(state.flavorName);
      final initialVolumes = <String, double>{};

      if (recipe == null) {
        print('Recipe not found for flavor: ${state.flavorName}'); // Debug log
        throw Exception('Recipe not found for flavor: ${state.flavorName}');
      }

      print(
        'Recipe found: ${recipe.flavorName} with ratios: ${recipe.ratios}',
      ); // Debug log
      // Safely copy the ratios to initial volumes map with 0.0 values
      recipe.ratios.forEach((fruit, _) {
        initialVolumes[fruit] = 0.0;
      });

      state = state.copyWith(
        masterRecipe: recipe,
        isLoading: false,
        error: null,
        initialSweetenerVolumes: initialVolumes,
        sweetenerVolumes: Map<String, double>.from(initialVolumes),
      );
    } catch (e) {
      print('Error loading recipe: $e'); // Debug log
      // Handle any database or conversion errors
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
        // Explicitly set masterRecipe to null on error
        masterRecipe: null,
      );
      // Do not rethrow here; the View should read state.error and render accordingly.
    }
  }

  // This is the core logic
  void calculateRatios(double mainVolume) {
    final masterRecipe = state.masterRecipe;
    if (masterRecipe == null) {
      return;
    }

    final newVolumes = <String, double>{};
    final ratios =
        masterRecipe.ratios; // Get ratios from the safely unwrapped recipe

    // Calculate the new volume for each sweetener
    if (ratios.isNotEmpty) {
      for (final entry in ratios.entries) {
        final fruit = entry.key;
        final ratio = entry.value;
        if (ratio.isFinite) {
          newVolumes[fruit] = mainVolume * ratio;
        } else {
          newVolumes[fruit] = 0.0; // Safe fallback for non-finite values
        }
      }
    }

    // Update the state with the new main volume AND
    // set BOTH initial and editable volumes to the new calculation.
    // Preserve adjusted fruits that were manually changed by user
    final preservedAdjustedFruits = <String>{};
    for (final fruit in state.adjustedFruits) {
      // Only preserve if the user had manually changed this fruit
      final currentUserValue = state.sweetenerVolumes[fruit] ?? 0.0;
      final newCalculatedValue = newVolumes[fruit] ?? 0.0;
      // If user value differs from new calculated value, preserve the adjustment
      if ((currentUserValue - newCalculatedValue).abs() > 0.001) {
        preservedAdjustedFruits.add(fruit);
      }
    }
    
    state = state.copyWith(
      mainFruitVolume: mainVolume,
      initialSweetenerVolumes: newVolumes, // Set the 'original' copy
      sweetenerVolumes: newVolumes, // Set the 'editable' copy
      adjustedFruits: preservedAdjustedFruits, // Preserve only truly adjusted fruits
    );
  }

  // Allows user to manually change a calculated value
  void updateSweetenerVolume(String fruit, double newVolume) {
    // Create a new map based on the old one
    final newVolumes = Map<String, double>.from(state.sweetenerVolumes);
    newVolumes[fruit] = newVolume;

    // Track that this fruit has been manually adjusted
    final newAdjustedFruits = Set<String>.from(state.adjustedFruits);
    
    // Check if the new value is different from the initial calculated value
    final initialValue = state.initialSweetenerVolumes[fruit] ?? 0.0;
    
    // Only mark as adjusted if:
    // 1. We have a calculated value (initialValue > 0.001)
    // 2. The user's new value is significantly different from the calculated value
    if (initialValue > 0.001 && (newVolume - initialValue).abs() > 0.001) {
      // User has manually changed a calculated value
      newAdjustedFruits.add(fruit);
    } else if (initialValue > 0.001 && (newVolume - initialValue).abs() <= 0.001) {
      // User has set value back to calculated value, remove adjustment
      newAdjustedFruits.remove(fruit);
    } else {
      // No calculation done yet, don't mark as adjusted
      newAdjustedFruits.remove(fruit);
    }

    // Update the state with the new map and adjusted fruits
    state = state.copyWith(
      sweetenerVolumes: newVolumes,
      adjustedFruits: newAdjustedFruits,
    );
  }
}
