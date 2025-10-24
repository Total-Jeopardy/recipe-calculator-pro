// lib/presentation/views/screens/batch_history_view.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:my_first_app/core/constants/constants.dart';
import 'package:my_first_app/presentation/viewmodels/batch_history_viewmodel.dart';
import 'package:my_first_app/presentation/viewmodels/providers.dart';
import 'package:my_first_app/data/models/batch_model.dart';
import 'package:my_first_app/presentation/views/screens/batch_detail_view.dart';

class BatchHistoryView extends ConsumerWidget {
  const BatchHistoryView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(batchHistoryViewModelProvider);
    final notifier = ref.read(batchHistoryViewModelProvider.notifier);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // Auto-detect filter based on current batches if no filter is set
    if (state.selectedFlavor == null && state.filteredBatches.isNotEmpty && state.allBatches.isNotEmpty) {
      final firstBatchFlavor = state.filteredBatches.first.flavorName;
      // Only auto-set if all visible batches have the same flavor and it's not already being set
      if (state.filteredBatches.every((batch) => batch.flavorName == firstBatchFlavor) && 
          state.filteredBatches.length < state.allBatches.length) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          notifier.filterByFlavor(firstBatchFlavor);
        });
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Batch History"), centerTitle: true),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isSmallScreen = constraints.maxWidth < 400;
          final padding = isSmallScreen
              ? kDefaultPadding * 0.5
              : kDefaultPadding;

          return Column(
            children: [
              // Search Bar
              Padding(
                padding: EdgeInsets.all(padding),
                child: TextField(
                  onChanged: (value) => notifier.search(value),
                  decoration: InputDecoration(
                    hintText: "Search by flavor...",
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: isDark
                        ? kDarkBackgroundColor
                        : kLightBackgroundColor,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(kDefaultRadius),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),

              // Filter Chips
              SizedBox(
                height: isSmallScreen ? 40 : 50,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(horizontal: padding),
                  children: [
                    _FilterChip(
                      label: "All",
                      isSelected: state.selectedFlavor == null,
                      onTap: () => notifier.filterByFlavor(null),
                      color: kPrimaryColor,
                      isSmallScreen: isSmallScreen,
                    ),
                    SizedBox(width: isSmallScreen ? 4 : 8),
                    _FilterChip(
                      label: "CROWN",
                      isSelected: state.selectedFlavor == "CROWN",
                      onTap: () => notifier.filterByFlavor("CROWN"),
                      color: kCrownColor,
                      isSmallScreen: isSmallScreen,
                    ),
                    SizedBox(width: isSmallScreen ? 4 : 8),
                    _FilterChip(
                      label: "BLUSH",
                      isSelected: state.selectedFlavor == "BLUSH",
                      onTap: () => notifier.filterByFlavor("BLUSH"),
                      color: kBlushColor,
                      isSmallScreen: isSmallScreen,
                    ),
                    SizedBox(width: isSmallScreen ? 4 : 8),
                    _FilterChip(
                      label: "GOLD RUSH",
                      isSelected: state.selectedFlavor == "GOLD RUSH",
                      onTap: () => notifier.filterByFlavor("GOLD RUSH"),
                      color: kGoldRushColor,
                      isSmallScreen: isSmallScreen,
                    ),
                  ],
                ),
              ),

              SizedBox(
                height: isSmallScreen ? kDefaultPadding * 0.5 : kDefaultPadding,
              ),

              // Batch List
              Expanded(
                child: _buildBatchList(
                  state,
                  context,
                  isDark,
                  ref,
                  isSmallScreen,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBatchList(
    BatchHistoryState state,
    BuildContext context,
    bool isDark,
    WidgetRef ref,
    bool isSmallScreen,
  ) {
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: kRedError),
            const SizedBox(height: 16),
            Text(state.error!, style: const TextStyle(color: kRedError)),
          ],
        ),
      );
    }

    if (state.filteredBatches.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inbox_outlined,
              size: isSmallScreen ? 48 : 64,
              color: isDark
                  ? kDarkSecondaryTextColor
                  : kLightSecondaryTextColor,
            ),
            SizedBox(height: isSmallScreen ? 12 : 16),
            Text(
              state.searchQuery.isNotEmpty || state.selectedFlavor != null
                  ? "No batches match your filters"
                  : "No batches recorded yet",
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: isDark
                    ? kDarkSecondaryTextColor
                    : kLightSecondaryTextColor,
                fontSize: isSmallScreen ? 16 : null,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        await ref.read(batchHistoryViewModelProvider.notifier).refresh();
      },
      child: ListView.builder(
        padding: EdgeInsets.symmetric(
          horizontal: isSmallScreen ? kDefaultPadding * 0.5 : kDefaultPadding,
        ),
        itemCount: state.filteredBatches.length,
        itemBuilder: (context, index) {
          final batch = state.filteredBatches[index];
          final isActive = state.activeCardIndex == index;
          return _BatchCard(
            batch: batch,
            isDark: isDark,
            isSmallScreen: isSmallScreen,
            isActive: isActive,
            onTap: () {
              // Navigate to batch detail screen
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => BatchDetailView(batchId: batch.id),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// Filter Chip Widget
class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
    required this.color,
    this.isSmallScreen = false,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final Color color;
  final bool isSmallScreen;

  Color _getTextColorForBackground(Color backgroundColor) {
    // Calculate luminance to determine if text should be black or white
    final luminance = backgroundColor.computeLuminance();
    return luminance > 0.5 ? Colors.black : Colors.white;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: isSmallScreen ? kDefaultPadding : kDefaultPadding * 1.5,
          vertical: isSmallScreen ? 6 : 8,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? color
              : (isDark ? kDarkBackgroundColor : kLightBackgroundColor),
          borderRadius: BorderRadius.circular(kDefaultRadius),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected
                ? _getTextColorForBackground(color)
                : (isDark ? kDarkTextColor : kLightTextColor),
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            fontSize: isSmallScreen ? 12 : null,
          ),
        ),
      ),
    );
  }
}

// Batch Card Widget
class _BatchCard extends StatelessWidget {
  const _BatchCard({
    required this.batch,
    required this.isDark,
    this.isSmallScreen = false,
    this.isActive = false,
    this.onTap,
  });

  final Batch batch;
  final bool isDark;
  final bool isSmallScreen;
  final bool isActive;
  final VoidCallback? onTap;

  Color _getFlavorColor() {
    switch (batch.flavorName) {
      case "CROWN":
        return kCrownColor;
      case "BLUSH":
        return kBlushColor;
      case "GOLD RUSH":
        return kGoldRushColor;
      default:
        return kPrimaryColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMMM dd, yyyy'); // November 15, 2023
    final formattedDate = dateFormat.format(batch.date);

    return Card(
      margin: EdgeInsets.only(
        bottom: isSmallScreen ? kDefaultPadding * 0.5 : kDefaultPadding,
      ),
      elevation: isActive ? 12 : 2, // Even more distinct elevation
      color: isActive
          ? _getFlavorColor().withOpacity(0.2)
          : null, // Even more visible background
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(kDefaultRadius),
        side: isActive
            ? BorderSide(
                color: _getFlavorColor(),
                width: 4,
              ) // Even thicker border
            : BorderSide(
                color: Colors.grey.withOpacity(0.3),
                width: 1,
              ), // More visible border for inactive
      ),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(kDefaultRadius),
          child: Padding(
            padding: EdgeInsets.all(
              isSmallScreen ? kDefaultPadding * 0.75 : kDefaultPadding,
            ),
            child: Row(
              children: [
                // Left side: Date, Flavor, Badge
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Date
                      Text(
                        formattedDate,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: isDark
                              ? kDarkSecondaryTextColor
                              : kLightSecondaryTextColor,
                          fontSize: isSmallScreen ? 10 : null,
                        ),
                      ),
                      SizedBox(height: isSmallScreen ? 2 : 4),
                      // Flavor Name
                      Text(
                        batch.flavorName,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: _getFlavorColor(),
                              fontWeight: FontWeight.bold,
                              fontSize: isSmallScreen ? 14 : null,
                            ),
                      ),
                      SizedBox(height: isSmallScreen ? 4 : 8),
                      // Badge (Standard or Adjusted)
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: isSmallScreen ? 8 : 12,
                          vertical: isSmallScreen ? 2 : 4,
                        ),
                        decoration: BoxDecoration(
                          color: batch.wasAppliedToMaster
                              ? kPrimaryColor.withOpacity(0.2)
                              : kGreenSuccess.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          batch.wasAppliedToMaster ? "Adjusted" : "Standard",
                          style: TextStyle(
                            color: batch.wasAppliedToMaster
                                ? kPrimaryColor
                                : kGreenSuccess,
                            fontSize: isSmallScreen ? 10 : 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Right side: Volume + Arrow
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      "${batch.mainFruitVolume.toStringAsFixed(0)} Liters",
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: isSmallScreen ? 16 : null,
                      ),
                    ),
                    SizedBox(height: isSmallScreen ? 4 : 8),
                    Icon(
                      Icons.arrow_forward_ios,
                      size: isSmallScreen ? 12 : 16,
                      color: isDark
                          ? kDarkSecondaryTextColor
                          : kLightSecondaryTextColor,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
