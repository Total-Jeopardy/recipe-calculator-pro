import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_first_app/data/repositories/app_database.dart';

// State definition
class MasterRecipeState {
  final bool isLoading;
  final List<Recipe> recipes;
  final String? error;

  MasterRecipeState({
    this.isLoading = true,
    this.recipes = const [],
    this.error,
  });

  MasterRecipeState copyWith({
    bool? isLoading,
    List<Recipe>? recipes,
    String? error,
  }) {
    return MasterRecipeState(
      isLoading: isLoading ?? this.isLoading,
      recipes: recipes ?? this.recipes,
      error: error,
    );
  }
}

// ViewModel definition
class MasterRecipeViewModel extends StateNotifier<MasterRecipeState> {
  final AppDatabase _database;

  MasterRecipeViewModel(this._database) : super(MasterRecipeState()) {
    loadRecipes();
  }

  Future<void> loadRecipes() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final recipes = await _database.getAllRecipes();
      state = state.copyWith(isLoading: false, recipes: recipes);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: "Failed to load recipes: $e",
      );
    }
  }

  Future<void> updateRecipeRatios(
    int recipeId,
    Map<String, double> newRatios,
  ) async {
    state = state.copyWith(isLoading: true);
    try {
      await _database.updateRecipe(
        RecipesCompanion(id: Value(recipeId), ratios: Value(newRatios)),
      );
      await loadRecipes(); // Reload to reflect changes
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: "Failed to update recipe: $e",
      );
    }
  }

  Future<void> resetRecipeToDefault(int recipeId, String flavorName) async {
    final defaultRatios = _getDefaultRatiosFor(flavorName);
    if (defaultRatios != null) {
      await updateRecipeRatios(recipeId, defaultRatios);
    }
  }

  Map<String, double>? _getDefaultRatiosFor(String flavorName) {
    switch (flavorName) {
      case "CROWN":
        return {"banana": 0.105, "date": 0.026, "ginger": 0.010};
      case "BLUSH":
        return {"beetroot": 0.050, "date": 0.067, "ginger": 0.025};
      case "GOLD RUSH":
        return {"date": 0.067, "ginger": 0.033};
      default:
        return null;
    }
  }
}
