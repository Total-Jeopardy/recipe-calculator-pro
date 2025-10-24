// lib/views/new_batch_view.dart
import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_first_app/core/constants/constants.dart';
import 'package:my_first_app/presentation/viewmodels/new_batch_viewmodel.dart';
import 'package:my_first_app/presentation/viewmodels/providers.dart';
import 'package:my_first_app/presentation/views/screens/confirm_apply_view.dart';

class NewBatchView extends ConsumerStatefulWidget {
  final String flavorName;

  const NewBatchView({super.key, required this.flavorName});

  @override
  ConsumerState<NewBatchView> createState() => _NewBatchViewState();
}

class _NewBatchViewState extends ConsumerState<NewBatchView> {
  // Controller for the main fruit volume
  late final TextEditingController _mainVolumeController;
  // A map to hold a controller for each sweetener
  final Map<String, TextEditingController> _sweetenerControllers = {};
  // A map to hold focus nodes for each sweetener
  final Map<String, FocusNode> _sweetenerFocusNodes = {};

  @override
  void initState() {
    super.initState();
    _mainVolumeController = TextEditingController();
  }

  @override
  void dispose() {
    _mainVolumeController.dispose();
    for (final controller in _sweetenerControllers.values) {
      controller.dispose();
    }
    for (final focusNode in _sweetenerFocusNodes.values) {
      focusNode.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(newBatchViewModelProvider(widget.flavorName));
    final notifier = ref.read(
      newBatchViewModelProvider(widget.flavorName).notifier,
    );
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // --- Controller Management ---
    // This logic runs inside build() to be reactive to state changes.

    // 1. Check if controllers need to be created
    if (state.masterRecipe != null && _sweetenerControllers.isEmpty) {
      final ratios = state.masterRecipe!.ratios;
      for (final fruit in ratios.keys) {
        final controller = TextEditingController();
        final focusNode = FocusNode();
        
        controller.addListener(() {
          final newVolume = double.tryParse(controller.text) ?? 0.0;
          // Prevent infinite loops by checking if the state already matches
          if (state.sweetenerVolumes[fruit] != newVolume) {
            notifier.updateSweetenerVolume(fruit, newVolume);
          }
        });
        
        // Add focus listener to restore default value when field loses focus and is empty
        focusNode.addListener(() {
          if (!focusNode.hasFocus && controller.text.isEmpty) {
            // Restore the default value from state when field loses focus and is empty
            final defaultVolume = state.sweetenerVolumes[fruit] ?? 0.0;
            controller.text = defaultVolume.toStringAsFixed(2);
          }
        });
        
        _sweetenerControllers[fruit] = controller;
        _sweetenerFocusNodes[fruit] = focusNode;
      }
    }

    // 2. Synchronize controller text with the state
    // This ensures that after a "Recalculate", the text fields update.
    _sweetenerControllers.forEach((fruit, controller) {
      final stateVolume = state.sweetenerVolumes[fruit] ?? 0.0;
      final stateText = stateVolume.toStringAsFixed(2);
      // Update only if different to avoid moving the cursor unnecessarily
      if (controller.text != stateText) {
        // Use a post-frame callback to avoid updating during build
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            controller.text = stateText;
          }
        });
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Flavor: ${state.flavorName}"),
            if (state.masterRecipe != null)
              Text(
                "Recipe Version: ${state.masterRecipe!.id}", // Using ID as version
                style: Theme.of(context).textTheme.bodySmall,
              ),
          ],
        ),
      ),
      body: state.isLoading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(color: kPrimaryColor),
                  const SizedBox(height: 16),
                  Text(
                    'Loading recipe...',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            )
          : state.error != null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: kRedError),
                  const SizedBox(height: 16),
                  Text(
                    'Error loading recipe',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Text(
                      state.error ?? 'Unknown error',
                      style: Theme.of(context).textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Go Back'),
                  ),
                ],
              ),
            )
          : state.masterRecipe == null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.local_drink_outlined, size: 48, color: kPrimaryColor),
                  const SizedBox(height: 16),
                  Text(
                    'No recipe found',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Please try again or contact support.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Go Back'),
                  ),
                ],
              ),
            )
          : LayoutBuilder(
              builder: (context, constraints) {
                final isSmallScreen = constraints.maxWidth < 400;
                final padding = isSmallScreen ? kDefaultPadding * 0.5 : kDefaultPadding;
                
                return Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.all(padding),
                        child: Column(
                          children: [
                            // --- Main Fruit Volume Card ---
                            _InputCard(
                              title: "Main Fruit Volume (L)",
                              child: TextField(
                                controller: _mainVolumeController,
                                keyboardType: const TextInputType.numberWithOptions(
                                  decimal: true,
                                ),
                                decoration: const InputDecoration(
                                  hintText: "Enter volume (numbers only)",
                                  helperText: "Enter a valid number (e.g., 10.5)",
                                ),
                                onChanged: (value) {
                                  // Validate input in real-time
                                  if (value.isNotEmpty && !RegExp(r'^\d*\.?\d*$').hasMatch(value)) {
                                    // Show error for invalid characters
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text("Please enter numbers only"),
                                        duration: Duration(seconds: 2),
                                        backgroundColor: kRedError,
                                      ),
                                    );
                                  }
                                },
                                onEditingComplete: () {
                                  final volume =
                                      double.tryParse(_mainVolumeController.text) ??
                                      0.0;
                                  if (volume <= 0) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text("Please enter a valid volume greater than 0"),
                                        duration: Duration(seconds: 2),
                                        backgroundColor: kRedError,
                                      ),
                                    );
                                    return;
                                  }
                                  notifier.calculateRatios(volume);
                                  FocusScope.of(context).unfocus(); // Hide keyboard
                                },
                              ),
                            ),
                            SizedBox(height: isSmallScreen ? kDefaultPadding * 0.5 : kDefaultPadding),

                            // --- Sweetener Fruits Card ---
                            _InputCard(
                              title: "Sweetener Fruits",
                              child: Column(
                                children: (state.masterRecipe?.ratios.keys ?? [])
                                    .map((fruit) {
                                      final controller =
                                          _sweetenerControllers[fruit];
                                      if (controller == null) {
                                        return const SizedBox.shrink();
                                      }
                                      return _SweetenerRow(
                                        fruitName: fruit,
                                        controller: controller,
                                        focusNode: _sweetenerFocusNodes[fruit]!,
                                        isAdjusted: state.adjustedFruits.contains(fruit),
                                        isSmallScreen: isSmallScreen,
                                      );
                                    })
                                    .toList(),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // --- Bottom Action Buttons ---
                    SafeArea(
                      child: Container(
                        padding: EdgeInsets.all(padding),
                        // This gives it a slight border on top in light mode
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          border: isDark
                              ? null
                              : Border(
                                  top: BorderSide(color: Colors.grey[200]!, width: 1),
                                ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min, // Prevent unnecessary expansion
                          children: [
                            // Calculate/Recalculate Button
                            _ActionButton(
                              text: state.mainFruitVolume > 0 ? "Recalculate" : "Calculate",
                              onPressed: () {
                                final volume =
                                    double.tryParse(_mainVolumeController.text) ??
                                    0.0;
                                notifier.calculateRatios(volume);
                                FocusScope.of(context).unfocus(); // Hide keyboard
                              },
                              // Use the correct button colors from your mockup
                              color: isDark
                                  ? kDarkButtonRecalculate
                                  : kLightButtonRecalculate,
                              textColor: isDark ? Colors.white : kPrimaryColor,
                              icon: state.mainFruitVolume > 0 ? Icons.refresh : Icons.calculate,
                            ),
                            SizedBox(height: isSmallScreen ? kDefaultPadding * 0.25 : kDefaultPadding / 2),
                            // Save Batch Button
                            _ActionButton(
                              text: "Save Batch",
                              onPressed: state.mainFruitVolume > 0 ? () => _confirmSaveBatch(context, state) : null,
                              color: kGreenSuccess,
                              textColor: Colors.white,
                              icon: Icons.save,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }

  Future<void> _confirmSaveBatch(BuildContext context, NewBatchState state) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Save Batch?"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Flavor: ${state.flavorName}"),
            Text("Main Volume: ${state.mainFruitVolume.toStringAsFixed(2)}L"),
            const SizedBox(height: 8),
            if (state.adjustedFruits.isNotEmpty) ...[
              const Text("Adjusted ingredients:", style: TextStyle(fontWeight: FontWeight.bold)),
              ...state.adjustedFruits.map((fruit) => Text("• ${fruit[0].toUpperCase()}${fruit.substring(1)}")),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text("Save"),
          ),
        ],
      ),
    );

    if (confirm == true) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ConfirmApplyView(batchState: state),
        ),
      );
    }
  }
}

/// A reusable card widget for input sections
class _InputCard extends StatelessWidget {
  const _InputCard({required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      // Use Card's default color from theme
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(kDefaultRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(kDefaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: kDefaultPadding),
            child,
          ],
        ),
      ),
    );
  }
}

/// A reusable row for the sweetener fruit text fields
class _SweetenerRow extends StatelessWidget {
  const _SweetenerRow({
    required this.fruitName, 
    required this.controller,
    required this.focusNode,
    this.isAdjusted = false,
    this.isSmallScreen = false,
  });

  final String fruitName;
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool isAdjusted;
  final bool isSmallScreen;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: isSmallScreen ? kDefaultPadding * 0.25 : kDefaultPadding / 2,
      ),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    // Capitalize the first letter
                    fruitName.replaceFirst(fruitName[0], fruitName[0].toUpperCase()),
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontSize: isSmallScreen ? 14 : null,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (isAdjusted) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: isSmallScreen ? 4 : 6, 
                      vertical: isSmallScreen ? 1 : 2,
                    ),
                    decoration: BoxDecoration(
                      color: kRedError.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      "Adjusted",
                      style: TextStyle(
                        color: kRedError,
                        fontSize: isSmallScreen ? 8 : 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(
            width: isSmallScreen ? 60 : 80,
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              textAlign: TextAlign.right,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              style: TextStyle(
                fontSize: isSmallScreen ? 14 : null,
              ),
              // Add onTap to select all text for easy editing
              onTap: () {
                controller.selection = TextSelection(
                  baseOffset: 0,
                  extentOffset: controller.text.length,
                );
              },
              // Add validation for sweetener volumes
              onChanged: (value) {
                // Validate input in real-time
                if (value.isNotEmpty && !RegExp(r'^\d*\.?\d*$').hasMatch(value)) {
                  // Show error for invalid characters
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Please enter numbers only"),
                      duration: Duration(seconds: 2),
                      backgroundColor: kRedError,
                    ),
                  );
                }
              },
              // Add onSubmitted to handle when user presses enter
              onSubmitted: (value) {
                FocusScope.of(context).unfocus();
              },
              // Use the InputDecoration from our theme
              decoration: InputDecoration(
                contentPadding: EdgeInsets.all(isSmallScreen ? 8 : 10),
                // Add border color for adjusted values
                border: isAdjusted 
                    ? OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: kRedError, width: 1),
                      )
                    : null,
                // Add hint text to show it's editable
                hintText: "0.00",
                hintStyle: TextStyle(
                  fontSize: isSmallScreen ? 12 : 14,
                  color: Colors.grey.withOpacity(0.6),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            "L", 
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: isSmallScreen ? 12 : null,
            ),
          ),
        ],
      ),
    );
  }
}

/// A reusable full-width action button
class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.text,
    required this.onPressed,
    required this.color,
    required this.textColor,
    this.icon,
  });

  final String text;
  final VoidCallback? onPressed;
  final Color color;
  final Color textColor;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: textColor,
          padding: const EdgeInsets.symmetric(vertical: kDefaultPadding),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(kDefaultRadius),
          ),
          elevation: onPressed != null ? 2 : 0,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 20),
              const SizedBox(width: 8),
            ],
            Text(text, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
