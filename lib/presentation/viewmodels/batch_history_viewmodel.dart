// lib/presentation/viewmodels/batch_history_viewmodel.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_first_app/data/models/batch_model.dart';
import 'package:my_first_app/data/repositories/app_database.dart';

// 1. Define the State
class BatchHistoryState {
  final bool isLoading;
  final List<Batch> allBatches;
  final List<Batch> filteredBatches;
  final String searchQuery;
  final String? selectedFlavor; // null = "All"
  final String? error;
  final int? activeCardIndex; // Track which card is currently active

  BatchHistoryState({
    this.isLoading = true,
    this.allBatches = const [],
    this.filteredBatches = const [],
    this.searchQuery = "",
    this.selectedFlavor,
    this.error,
    this.activeCardIndex,
  });

  BatchHistoryState copyWith({
    bool? isLoading,
    List<Batch>? allBatches,
    List<Batch>? filteredBatches,
    String? searchQuery,
    String? selectedFlavor,
    String? error,
    int? activeCardIndex,
  }) {
    return BatchHistoryState(
      isLoading: isLoading ?? this.isLoading,
      allBatches: allBatches ?? this.allBatches,
      filteredBatches: filteredBatches ?? this.filteredBatches,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedFlavor: selectedFlavor, // Allow explicit null values
      error: error,
      activeCardIndex: activeCardIndex, // Allow explicit null values
    );
  }
}

// 2. Define the ViewModel
class BatchHistoryViewModel extends StateNotifier<BatchHistoryState> {
  final AppDatabase _database;

  BatchHistoryViewModel(this._database) : super(BatchHistoryState()) {
    loadBatches();
  }

  // Load all batches from database
  Future<void> loadBatches() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      print("Loading batches from database...");
      final dbBatches = await _database.getAllBatches();
      print("Found ${dbBatches.length} batches in database");
      final batches = dbBatches
          .map(
            (dbBatch) => Batch(
              id: dbBatch.id,
              date: dbBatch.date,
              flavorName: dbBatch.flavorName,
              wasAppliedToMaster: dbBatch.wasAppliedToMaster,
              mainFruitVolume: dbBatch.mainFruitVolume,
              volumesUsed: dbBatch.volumesUsed, // Added this line
            ),
          )
          .toList();
      print("Successfully loaded ${batches.length} batches");
      state = state.copyWith(
        isLoading: false,
        allBatches: batches,
        filteredBatches: batches,
      );
    } catch (e) {
      print("Error loading batches: $e");
      state = state.copyWith(
        isLoading: false,
        error: "Failed to load batches: $e",
      );
    }
  }

  // Filter by flavor
  void filterByFlavor(String? flavor) {
    state = state.copyWith(selectedFlavor: flavor);
    _applyFilters();
  }

  // Search by text
  void search(String query) {
    state = state.copyWith(searchQuery: query);
    _applyFilters();
  }

  // Apply both filters (flavor + search)
  void _applyFilters() {
    List<Batch> filtered = state.allBatches;

    // Filter by flavor
    if (state.selectedFlavor != null) {
      filtered = filtered
          .where((batch) => batch.flavorName == state.selectedFlavor)
          .toList();
    }

    // Filter by search query
    if (state.searchQuery.isNotEmpty) {
      final query = state.searchQuery.toLowerCase();
      filtered = filtered.where((batch) {
        return batch.flavorName.toLowerCase().contains(query) ||
            batch.date.toString().contains(query) ||
            batch.mainFruitVolume.toString().contains(query);
      }).toList();
    }

    state = state.copyWith(filteredBatches: filtered);
  }

  // Set active card
  void setActiveCard(int? index) {
    state = state.copyWith(activeCardIndex: index);
  }

  // Refresh data
  Future<void> refresh() async {
    await loadBatches();
  }
}
