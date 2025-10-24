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
      case "CLASSIC SMOOTHIE":
        return {"strawberry": 0.4, "banana": 0.3, "yogurt": 0.2, "honey": 0.1};
      case "ENERGY BOOST":
        return {"orange": 0.5, "carrot": 0.3, "ginger": 0.1, "lemon": 0.1};
      case "TROPICAL BLEND":
        return {"mango": 0.4, "pineapple": 0.4, "coconut": 0.2};
      default:
        return null;
    }
  }
}
