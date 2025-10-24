import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_first_app/core/constants/constants.dart';
import 'package:my_first_app/presentation/viewmodels/providers.dart';
import 'package:my_first_app/data/repositories/app_database.dart';

class MasterRecipeView extends ConsumerWidget {
  const MasterRecipeView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(masterRecipeViewModelProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Master Recipe Manager"),
        centerTitle: true,
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : state.error != null
          ? Center(child: Text("Error: ${state.error}"))
          : LayoutBuilder(
              builder: (context, constraints) {
                final isSmallScreen = constraints.maxWidth < 400;
                final padding = isSmallScreen ? kDefaultPadding * 0.5 : kDefaultPadding;
                
                return ListView.builder(
                  padding: EdgeInsets.all(padding),
                  itemCount: state.recipes.length,
                  itemBuilder: (context, index) {
                    final recipe = state.recipes[index];
                    return _RecipeCard(recipe: recipe, isSmallScreen: isSmallScreen);
                  },
                );
              },
            ),
    );
  }
}

class _RecipeCard extends ConsumerStatefulWidget {
  final Recipe recipe;
  final bool isSmallScreen;

  const _RecipeCard({required this.recipe, this.isSmallScreen = false});

  @override
  ConsumerState<_RecipeCard> createState() => _RecipeCardState();
}

class _RecipeCardState extends ConsumerState<_RecipeCard> {
  late Map<String, TextEditingController> _controllers;

  @override
  void initState() {
    super.initState();
    _controllers = {
      for (var entry in widget.recipe.ratios.entries)
        entry.key: TextEditingController(text: entry.value.toString()),
    };
  }

  @override
  void dispose() {
    for (var controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _saveChanges() {
    final newRatios = <String, double>{};
    for (var entry in _controllers.entries) {
      newRatios[entry.key] = double.tryParse(entry.value.text) ?? 0.0;
    }
    ref
        .read(masterRecipeViewModelProvider.notifier)
        .updateRecipeRatios(widget.recipe.id, newRatios);
  }

  void _resetToDefault() {
    ref
        .read(masterRecipeViewModelProvider.notifier)
        .resetRecipeToDefault(widget.recipe.id, widget.recipe.flavorName);
  }

  @override
  Widget build(BuildContext context) {
    // Listen to state changes to rebuild the text controllers if the recipe is reset
    ref.listen(masterRecipeViewModelProvider, (previous, next) {
      final updatedRecipe = next.recipes.firstWhere(
        (r) => r.id == widget.recipe.id,
      );
      for (var entry in updatedRecipe.ratios.entries) {
        if (_controllers[entry.key]?.text != entry.value.toString()) {
          _controllers[entry.key]?.text = entry.value.toString();
        }
      }
    });

    return Card(
      margin: const EdgeInsets.only(bottom: kDefaultPadding),
      child: ExpansionTile(
        title: Text(
          widget.recipe.flavorName,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        onExpansionChanged: (isExpanded) {
          // Expansion state is handled by the ExpansionTile itself
        },
        children: [
          Padding(
            padding: const EdgeInsets.all(kDefaultPadding),
            child: Column(
              children: [
                ...widget.recipe.ratios.keys.map((fruit) {
                  return _RatioRow(
                    fruitName: fruit,
                    controller: _controllers[fruit]!,
                  );
                }),
                const SizedBox(height: kDefaultPadding),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: _resetToDefault,
                      child: const Text("Reset"),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: _saveChanges,
                      child: const Text("Save"),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RatioRow extends StatelessWidget {
  final String fruitName;
  final TextEditingController controller;

  const _RatioRow({required this.fruitName, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Expanded(
            child: Text(
              fruitName.capitalize(),
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
          SizedBox(
            width: 100,
            child: TextField(
              controller: controller,
              textAlign: TextAlign.right,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                contentPadding: EdgeInsets.all(10),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

extension StringExtension on String {
  String capitalize() {
    return "${this[0].toUpperCase()}${substring(1).toLowerCase()}";
  }
}
