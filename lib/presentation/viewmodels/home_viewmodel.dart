// lib/presentation/viewmodels/home_viewmodel.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_first_app/core/constants/constants.dart'; // Import for colors and icons

// 1. Updated Flavor class to hold two colors for a gradient and the correct IconData
class Flavor {
  final String name;
  final IconData icon; // Use IconData for Flutter icons
  final Color startColor; // First color for the gradient
  final Color endColor; // Second color for the gradient

  Flavor({
    required this.name,
    required this.icon,
    required this.startColor,
    required this.endColor,
  });
}

class HomeViewModel extends StateNotifier<List<Flavor>> {
  HomeViewModel() : super([]) {
    _loadFlavors();
  }

  void _loadFlavors() {
    // 2. Updated list with correct icons and gradient colors
    state = [
      Flavor(
        name: "CROWN",
        icon: kCrownIcon, // From constants.dart
        startColor: kCrownGradientStart, // From constants.dart
        endColor: kCrownGradientEnd, // From constants.dart
      ),
      Flavor(
        name: "BLUSH",
        icon: kBlushIcon, // From constants.dart
        startColor: kBlushGradientStart, // From constants.dart
        endColor: kBlushGradientEnd, // From constants.dart
      ),
      Flavor(
        name: "GOLD RUSH",
        icon: kGoldRushIcon, // From constants.dart
        startColor: kGoldRushGradientStart, // From constants.dart
        endColor: kGoldRushGradientEnd, // From constants.dart
      ),
    ];
  }
}
