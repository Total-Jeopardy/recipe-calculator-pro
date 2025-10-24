import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:my_first_app/core/constants/constants.dart';
import 'package:my_first_app/data/repositories/app_database.dart'; // Added
import 'package:my_first_app/presentation/viewmodels/batch_detail_viewmodel.dart';
import 'package:my_first_app/presentation/viewmodels/providers.dart';

class BatchDetailView extends ConsumerWidget {
  final int batchId;
  const BatchDetailView({super.key, required this.batchId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewModel = ref.watch(batchDetailViewModelProvider(batchId));
    final notifier = ref.read(batchDetailViewModelProvider(batchId).notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Batch Details"),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () {
              // TODO: Implement export to CSV/PDF
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Export functionality coming soon!"),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_forever),
            onPressed: () => _confirmDelete(context, notifier),
          ),
        ],
      ),
      body: viewModel.isLoading
          ? const Center(child: CircularProgressIndicator())
          : viewModel.error != null
          ? Center(child: Text("Error: ${viewModel.error}"))
          : _buildBatchDetails(context, viewModel),
    );
  }

  Widget _buildBatchDetails(BuildContext context, BatchDetailState state) {
    // Add a null check here for robustness. If the state is inconsistent,
    // this prevents a crash.
    if (state.batch == null || state.masterRecipe == null) {
      return const Center(child: Text("Batch data is unavailable."));
    }

    final batch = state.batch!; // Safe after null check above
    final masterRecipe = state.masterRecipe!; // Safe after null check above

    final calculatedVolumes = state.calculatedVolumes;
    final adjustedVolumes = state.adjustedVolumes;
    final deviations = state.deviations;

    final isAdjusted = batch.wasAppliedToMaster;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(kDefaultPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Card
          _buildHeaderCard(context, batch, masterRecipe, isAdjusted),
          const SizedBox(height: kDefaultPadding),

          // Summary Card
          _buildSummaryCard(context, batch, isAdjusted),
          const SizedBox(height: kDefaultPadding),

          // Ingredients Breakdown
          _buildIngredientsBreakdown(
            context,
            calculatedVolumes,
            adjustedVolumes,
            deviations,
          ),
          const SizedBox(height: kDefaultPadding),

          // Info Card for Adjustments
          if (isAdjusted) _buildAdjustmentInfoCard(context),
        ],
      ),
    );
  }

  Widget _buildHeaderCard(
    BuildContext context,
    Batche batch,
    Recipe masterRecipe,
    bool isAdjusted,
  ) {
    final theme = Theme.of(context);
    final flavorColor = _getFlavorColor(batch.flavorName);
    final flavorIcon = _getFlavorIcon(batch.flavorName);

    return Card(
      margin: EdgeInsets.zero,
      color: flavorColor,
      child: Padding(
        padding: const EdgeInsets.all(kDefaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(flavorIcon, color: Colors.white, size: 32),
                const SizedBox(width: kDefaultPadding / 2),
                Text(
                  batch.flavorName,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: kDefaultPadding / 2),
            Text(
              DateFormat('dd MMMM yyyy, HH:mm').format(batch.date),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: Colors.white70,
              ),
            ),
            const SizedBox(height: kDefaultPadding / 2),
            Text(
              "Recipe Version: ${masterRecipe.id}", // Assuming recipe.id is the version
              style: theme.textTheme.bodySmall?.copyWith(color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(
    BuildContext context,
    Batche batch,
    bool isAdjusted,
  ) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(kDefaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Summary",
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: kDefaultPadding),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Total Main Fruit Volume:",
                  style: theme.textTheme.bodyLarge,
                ),
                Text(
                  "${batch.mainFruitVolume.toStringAsFixed(2)} L",
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: kPrimaryColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: kDefaultPadding / 2),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Status:", style: theme.textTheme.bodyLarge),
                _buildStatusBadge(context, isAdjusted),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(BuildContext context, bool isAdjusted) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isAdjusted
            ? kRedError.withOpacity(0.2)
            : kGreenSuccess.withOpacity(0.2),
        borderRadius: BorderRadius.circular(kDefaultRadius / 2),
      ),
      child: Text(
        isAdjusted ? "Adjusted" : "Standard",
        style: theme.textTheme.bodySmall?.copyWith(
          color: isAdjusted ? kRedError : kGreenSuccess,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildIngredientsBreakdown(
    BuildContext context,
    Map<String, double> calculatedVolumes,
    Map<String, double> adjustedVolumes,
    Map<String, double> deviations,
  ) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(kDefaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Ingredients Breakdown",
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: kDefaultPadding),
            Table(
              columnWidths: const {
                0: FlexColumnWidth(3),
                1: FlexColumnWidth(2),
                2: FlexColumnWidth(2),
                3: FlexColumnWidth(1.5),
              },
              children: [
                TableRow(
                  children: [
                    Text(
                      "Ingredient",
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      "Calculated",
                      textAlign: TextAlign.end,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      "Adjusted",
                      textAlign: TextAlign.end,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      "Dev.",
                      textAlign: TextAlign.end,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                ...calculatedVolumes.keys.map((fruit) {
                  final calc = calculatedVolumes[fruit] ?? 0.0;
                  final adj = adjustedVolumes[fruit] ?? 0.0;
                  final dev = deviations[fruit] ?? 0.0;
                  return TableRow(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4.0),
                        child: Text(fruit.capitalize()),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4.0),
                        child: Text(
                          calc.toStringAsFixed(2),
                          textAlign: TextAlign.end,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4.0),
                        child: Text(
                          adj.toStringAsFixed(2),
                          textAlign: TextAlign.end,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4.0),
                        child: _buildDeviationBadge(context, dev),
                      ),
                    ],
                  );
                }),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeviationBadge(BuildContext context, double deviation) {
    final theme = Theme.of(context);
    Color bgColor;
    Color textColor;
    String text;

    if (deviation == 0) {
      bgColor = kGreenSuccess.withOpacity(0.2);
      textColor = kGreenSuccess;
      text = "0%";
    } else if (deviation > 0) {
      bgColor = kGoldRushColor.withOpacity(
        0.2,
      ); // Orange for positive deviation
      textColor = kGoldRushColor;
      text = "+${deviation.toStringAsFixed(1)}%";
    } else {
      bgColor = kRedError.withOpacity(0.2); // Red for negative deviation
      textColor = kRedError;
      text = "${deviation.toStringAsFixed(1)}%";
    }

    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(kDefaultRadius / 2),
        ),
        child: Text(
          text,
          style: theme.textTheme.bodySmall?.copyWith(
            color: textColor,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildAdjustmentInfoCard(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(kDefaultPadding),
        child: Row(
          children: [
            Icon(Icons.info_outline, color: theme.colorScheme.primary),
            const SizedBox(width: kDefaultPadding),
            Expanded(
              child: Text(
                "This batch was adjusted from the master recipe. Deviations indicate the percentage difference from the calculated standard.",
                style: theme.textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getFlavorColor(String flavorName) {
    switch (flavorName) {
      case "CROWN":
        return kCrownColor;
      case "BLUSH":
        return kBlushColor;
      case "GOLD RUSH":
        return kGoldRushColor;
      default:
        return Colors.grey;
    }
  }

  IconData _getFlavorIcon(String flavorName) {
    switch (flavorName) {
      case "CROWN":
        return kCrownIcon;
      case "BLUSH":
        return kBlushIcon;
      case "GOLD RUSH":
        return kGoldRushIcon;
      default:
        return Icons.local_drink;
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    BatchDetailViewModel notifier,
  ) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Batch?"),
        content: const Text(
          "Are you sure you want to delete this batch? This action cannot be undone.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: kRedError),
            child: const Text("Delete", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final success = await notifier.deleteBatch();
      if (success) {
        if (context.mounted) {
          Navigator.of(context).pop(); // Go back to history screen
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Batch deleted successfully!")),
          );
        }
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Failed to delete batch: ${notifier.state.error}"),
            ),
          );
        }
      }
    }
  }
}

extension StringExtension on String {
  String capitalize() {
    return "${this[0].toUpperCase()}${substring(1).toLowerCase()}";
  }
}
