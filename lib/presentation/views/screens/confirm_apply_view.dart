// lib/views/confirm_apply_view.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_first_app/core/constants/constants.dart';
import 'package:my_first_app/presentation/viewmodels/new_batch_viewmodel.dart'; // We need this
import 'package:my_first_app/presentation/viewmodels/providers.dart';

class ConfirmApplyView extends ConsumerStatefulWidget {
  // We require the entire state from the previous screen
  final NewBatchState batchState;

  const ConfirmApplyView({super.key, required this.batchState});

  @override
  ConsumerState<ConfirmApplyView> createState() => _ConfirmApplyViewState();
}

class _ConfirmApplyViewState extends ConsumerState<ConfirmApplyView> {
  // This holds the state of the "Apply Changes" toggle
  bool _applyChanges = false;
  
  // Check if there are any adjustments made
  bool get _hasAdjustments => widget.batchState.adjustedFruits.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    // Watch the new provider
    final state = ref.watch(confirmApplyViewModelProvider);
    final notifier = ref.read(confirmApplyViewModelProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text("Confirm Apply")),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(kDefaultPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: kDefaultPadding),

                // --- THIS IS THE NEW WIDGET ---
                Column(
                  children: widget.batchState.masterRecipe != null
                      ? widget.batchState.masterRecipe!.ratios.keys.map((
                          fruit,
                        ) {
                          // Get the original ratio
                          final ratio =
                              widget.batchState.masterRecipe!.ratios[fruit] ??
                              0.0;
                          // Calculate the original volume
                          final originalVolume =
                              widget.batchState.mainFruitVolume * ratio;

                          // Get the final, user-adjusted volume
                          final finalVolume =
                              widget.batchState.sweetenerVolumes[fruit] ?? 0.0;

                          // Check if they are different AND if this fruit was manually adjusted
                          final bool isAdjusted = widget.batchState.adjustedFruits.contains(fruit) &&
                              originalVolume.toStringAsFixed(2) !=
                              finalVolume.toStringAsFixed(2);

                          return _SummaryRow(
                            fruitName: fruit,
                            originalVolume: originalVolume,
                            finalVolume: finalVolume,
                            isAdjusted: isAdjusted,
                          );
                        }).toList()
                      : [],
                ),

                // --- END OF NEW WIDGET ---
                const SizedBox(height: kDefaultPadding * 2),
                Text(
                  "Calculated vs. Adjusted Fruit Volumes",
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: kDefaultPadding),

                // ... Summary List ...
                const SizedBox(height: kDefaultPadding * 2),

                // Action Selection Card
                Card(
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
                          "Choose Action",
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "How would you like to save this batch?",
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 16),
                        // Save Only Option
                        _ActionOption(
                          title: "Save Batch Only",
                          description: "Save this batch without affecting future recipes",
                          icon: Icons.save,
                          isSelected: !_applyChanges,
                          onTap: () {
                            setState(() {
                              _applyChanges = false;
                            });
                          },
                        ),
                        const SizedBox(height: 12),
                // Save and Apply Option
                _ActionOption(
                  title: "Save & Apply to Master",
                  description: _hasAdjustments 
                    ? "Save this batch and update the master recipe for future batches"
                    : "No adjustments made - this option is not available",
                  icon: Icons.update,
                  isSelected: _applyChanges,
                  onTap: _hasAdjustments ? () {
                    setState(() {
                      _applyChanges = true;
                    });
                  } : null, // Disable if no adjustments
                ),
                      ],
                    ),
                  ),
                ),

                // We need to leave space for the bottom button
                const SizedBox(height: 80),
              ],
            ),
          ),

          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(kDefaultPadding),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                border: Theme.of(context).brightness == Brightness.dark
                    ? null
                    : Border(top: BorderSide(color: Colors.grey[200]!, width: 1)),
              ),
              child: _ActionButton(
                text: _applyChanges ? "Save & Apply to Master" : "Save Batch",
                onPressed: () {
                  notifier
                      .saveBatch(
                        batchToSave: widget.batchState,
                        applyToMaster: _applyChanges,
                      )
                      .then((success) {
                        if (success && mounted) {
                          Navigator.of(context).popUntil((route) => route.isFirst);
                        }
                      });
                },
                color: kPrimaryColor,
                textColor: Colors.white,
                icon: _applyChanges ? Icons.update : Icons.save,
              ),
            ),
          ),

          // Loading overlay
          if (state.isLoading)
            Positioned.fill(
              child: Container(
                color: Colors.black.withOpacity(0.5),
                child: const Center(child: CircularProgressIndicator()),
              ),
            ),
        ],
      ),
    );
  }
}

// ... (at the bottom of the file)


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
  final VoidCallback onPressed;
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
          elevation: 2,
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

/// A reusable action option widget for selection
class _ActionOption extends StatelessWidget {
  const _ActionOption({
    required this.title,
    required this.description,
    required this.icon,
    required this.isSelected,
    this.onTap,
  });

  final String title;
  final String description;
  final IconData icon;
  final bool isSelected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isDisabled = onTap == null;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(kDefaultRadius),
      child: Container(
        padding: const EdgeInsets.all(kDefaultPadding),
        decoration: BoxDecoration(
          color: isDisabled 
              ? Colors.grey.withOpacity(0.1)
              : isSelected
                  ? kPrimaryColor.withOpacity(0.1)
                  : (isDark ? kDarkBackgroundColor : kLightBackgroundColor),
          borderRadius: BorderRadius.circular(kDefaultRadius),
          border: isDisabled
              ? Border.all(color: Colors.grey.withOpacity(0.3), width: 1)
              : isSelected
                  ? Border.all(color: kPrimaryColor, width: 2)
                  : Border.all(color: Colors.grey.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isDisabled 
                  ? Colors.grey 
                  : isSelected ? kPrimaryColor : (isDark ? kDarkTextColor : kLightTextColor),
              size: 24,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: isDisabled 
                          ? Colors.grey 
                          : isSelected ? kPrimaryColor : null,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: isDisabled 
                          ? Colors.grey 
                          : isDark ? kDarkSecondaryTextColor : kLightSecondaryTextColor,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected && !isDisabled)
              Icon(
                Icons.check_circle,
                color: kPrimaryColor,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }
}

// ... (at the bottom of the file, after _ActionButton)

/// A reusable row for the "Calculated vs. Adjusted" summary
class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.fruitName,
    required this.originalVolume,
    required this.finalVolume,
    required this.isAdjusted,
  });

  final String fruitName;
  final double originalVolume;
  final double finalVolume;
  final bool isAdjusted;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: kDefaultPadding / 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center, // Center align the content
        children: [
          // Fruit Name
          Expanded(
            child: Text(
              fruitName.replaceFirst(fruitName[0], fruitName[0].toUpperCase()),
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center, // Center align the text
            ),
          ),

          // Volumes - Center this section
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "${originalVolume.toStringAsFixed(2)}L",
                  style: TextStyle(
                    fontWeight: isAdjusted ? FontWeight.normal : FontWeight.bold,
                    color: isAdjusted ? kDarkSecondaryTextColor : null,
                    decoration: isAdjusted ? TextDecoration.lineThrough : null,
                  ),
                ),
                if (isAdjusted)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: Text(
                      "vs",
                      style: TextStyle(color: kDarkSecondaryTextColor),
                    ),
                  ),
                if (isAdjusted)
                  Text(
                    "${finalVolume.toStringAsFixed(2)}L",
                    style: const TextStyle(
                      color: kRedError, // Use red to highlight the change
                      fontWeight: FontWeight.bold,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
