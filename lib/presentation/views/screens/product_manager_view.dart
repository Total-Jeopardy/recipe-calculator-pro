import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_first_app/core/constants/constants.dart';

class ProductManagerView extends ConsumerStatefulWidget {
  const ProductManagerView({super.key});

  @override
  ConsumerState<ProductManagerView> createState() => _ProductManagerViewState();
}

class _ProductManagerViewState extends ConsumerState<ProductManagerView> {
  final List<String> _availableFruits = [
    'banana',
    'date',
    'ginger',
    'beetroot',
    'watermelon',
    'pineapple',
    'mango',
  ];
  final Set<String> _selectedFruits = {
    'banana',
    'date',
    'ginger',
    'beetroot',
    'watermelon',
    'pineapple',
    'mango',
  };
  final List<String> _availableFlavors = ['CROWN', 'BLUSH', 'GOLD RUSH'];
  final Set<String> _visibleFlavors = {'CROWN', 'BLUSH', 'GOLD RUSH'};
  double _roundingPrecision = 2.0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Product Manager"), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(kDefaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Flavor Management Section
            _buildSectionTitle(context, "Flavor Management"),
            _buildFlavorManagementCard(),
            const SizedBox(height: kDefaultPadding),

            // Fruit Management Section
            _buildSectionTitle(context, "Supporting Fruits"),
            _buildFruitManagementCard(),
            const SizedBox(height: kDefaultPadding),

            // Precision Settings Section
            _buildSectionTitle(context, "Calculation Settings"),
            _buildPrecisionSettingsCard(),
            const SizedBox(height: kDefaultPadding),

            // Save Changes Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saveChanges,
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPrimaryColor,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(
                    vertical: kDefaultPadding,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(kDefaultRadius),
                  ),
                ),
                child: const Text(
                  "Save Changes",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: kDefaultPadding / 2),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }

  Widget _buildFlavorManagementCard() {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(kDefaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Manage Recipe Flavors",
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: kDefaultPadding),
            Text(
              "Select which flavors are visible in the app:",
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(
                  context,
                ).textTheme.bodyMedium?.color?.withOpacity(0.7),
              ),
            ),
            const SizedBox(height: kDefaultPadding),
            ..._availableFlavors.map((flavor) => _buildFlavorToggle(flavor)),
          ],
        ),
      ),
    );
  }

  Widget _buildFlavorToggle(String flavor) {
    final isVisible = _visibleFlavors.contains(flavor);
    final flavorColor = _getFlavorColor(flavor);
    final flavorIcon = _getFlavorIcon(flavor);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: flavorColor.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(flavorIcon, color: flavorColor),
          ),
          const SizedBox(width: kDefaultPadding),
          Expanded(
            child: Text(
              flavor,
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
            ),
          ),
          Switch(
            value: isVisible,
            onChanged: (value) {
              setState(() {
                if (value) {
                  _visibleFlavors.add(flavor);
                } else {
                  _visibleFlavors.remove(flavor);
                }
              });
            },
            activeThumbColor: kPrimaryColor,
          ),
        ],
      ),
    );
  }

  Widget _buildFruitManagementCard() {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(kDefaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Supporting Fruits",
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: kDefaultPadding),
            Text(
              "Select which ingredients are available for recipes:",
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(
                  context,
                ).textTheme.bodyMedium?.color?.withOpacity(0.7),
              ),
            ),
            const SizedBox(height: kDefaultPadding),
            Wrap(
              spacing: 8.0,
              runSpacing: 8.0,
              children: _availableFruits
                  .map((fruit) => _buildFruitChip(fruit))
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFruitChip(String fruit) {
    final isSelected = _selectedFruits.contains(fruit);

    return FilterChip(
      label: Text(
        fruit.capitalize(),
        style: TextStyle(
          color: isSelected
              ? Colors.black
              : Theme.of(context).textTheme.bodyLarge?.color,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          if (selected) {
            _selectedFruits.add(fruit);
          } else {
            _selectedFruits.remove(fruit);
          }
        });
      },
      selectedColor: kPrimaryColor.withOpacity(0.3),
      checkmarkColor: Colors.black,
      backgroundColor: Theme.of(context).cardColor,
      side: BorderSide(
        color: isSelected ? kPrimaryColor : Colors.grey.withOpacity(0.3),
        width: 1,
      ),
    );
  }

  Widget _buildPrecisionSettingsCard() {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(kDefaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Volume Precision",
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: kDefaultPadding),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Decimal Places:",
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                Text(
                  _roundingPrecision.toInt().toString(),
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: kPrimaryColor,
                  ),
                ),
              ],
            ),
            Slider(
              value: _roundingPrecision,
              min: 0.0,
              max: 4.0,
              divisions: 4,
              onChanged: (value) {
                setState(() {
                  _roundingPrecision = value;
                });
              },
              activeColor: kPrimaryColor,
            ),
            Text(
              "This controls how many decimal places are shown in volume calculations.",
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(
                  context,
                ).textTheme.bodySmall?.color?.withOpacity(0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getFlavorColor(String flavor) {
    switch (flavor) {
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

  IconData _getFlavorIcon(String flavor) {
    switch (flavor) {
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

  void _saveChanges() {
    // TODO: Implement saving changes to SharedPreferences or database
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Product settings saved successfully!"),
        backgroundColor: kGreenSuccess,
      ),
    );
  }
}

extension StringExtension on String {
  String capitalize() {
    return "${this[0].toUpperCase()}${substring(1).toLowerCase()}";
  }
}
