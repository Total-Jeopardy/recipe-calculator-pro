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
        name: "CLASSIC SMOOTHIE",
        icon: Icons.local_drink, // Generic smoothie icon
        startColor: Colors.pink.shade300, // Pink gradient
        endColor: Colors.pink.shade600,
      ),
      Flavor(
        name: "ENERGY BOOST",
        icon: Icons.bolt, // Energy/lightning icon
        startColor: Colors.orange.shade300, // Orange gradient
        endColor: Colors.orange.shade600,
      ),
      Flavor(
        name: "TROPICAL BLEND",
        icon: Icons.wb_sunny, // Sun/tropical icon
        startColor: Colors.yellow.shade300, // Yellow gradient
        endColor: Colors.orange.shade500,
      ),
    ];
  }
}
