import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_first_app/core/constants/constants.dart';

class HelpAboutView extends ConsumerWidget {
  const HelpAboutView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Help & About"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(kDefaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // About Section
            _buildAboutCard(context),
            const SizedBox(height: kDefaultPadding),

            // How to Calculate Recipes
            _buildHelpSection(
              context,
              "How to Calculate Recipes",
              [
                "1. Select a recipe (Classic Smoothie, Energy Boost, or Tropical Blend) from the home screen",
                "2. Enter the main fruit volume in liters",
                "3. The app automatically calculates required sweetener volumes",
                "4. Adjust volumes if needed based on fruit sweetness",
                "5. Save the batch to record your production",
                "6. Optionally apply adjustments to update master formula"
              ],
              Icons.calculate,
            ),
            const SizedBox(height: kDefaultPadding),

            // Why Ratios Matter
            _buildHelpSection(
              context,
              "Why Ratios Matter",
              [
                "Consistent ratios ensure uniform taste across batches",
                "Master formulas provide baseline measurements",
                "Adjustments account for seasonal fruit sweetness variations",
                "Weighted averaging improves formula accuracy over time",
                "Tracking deviations helps optimize production processes"
              ],
              Icons.analytics,
            ),
            const SizedBox(height: kDefaultPadding),

            // How Deviations Update Master Formula
            _buildHelpSection(
              context,
              "How Deviations Update Master Formula",
              [
                "When you adjust volumes during production, these changes can be saved",
                "The 'Apply Changes' option updates the master formula using weighted averaging",
                "Alpha (α) parameter controls how much recent adjustments influence the formula",
                "Higher α = more influence from recent adjustments",
                "Lower α = formula changes more slowly, maintaining stability"
              ],
              Icons.trending_up,
            ),
            const SizedBox(height: kDefaultPadding),

            // App Information
            _buildAppInfoCard(context),
          ],
        ),
      ),
    );
  }

  Widget _buildAboutCard(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      color: kPrimaryColor.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(kDefaultPadding),
        child: Column(
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: kPrimaryColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.local_drink,
                size: 40,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: kDefaultPadding),
            Text(
              "Recipe Calculator Pro",
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: kPrimaryColor,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              "Professional recipe management and calculation",
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Theme.of(context).textTheme.bodyLarge?.color?.withOpacity(0.7),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: kDefaultPadding),
            Text(
              "Version 1.0.0",
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHelpSection(
    BuildContext context,
    String title,
    List<String> points,
    IconData icon,
  ) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(kDefaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: kPrimaryColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: kPrimaryColor),
                ),
                const SizedBox(width: kDefaultPadding),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: kDefaultPadding),
            ...points.map((point) => _buildHelpPoint(context, point)),
          ],
        ),
      ),
    );
  }

  Widget _buildHelpPoint(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 6,
            height: 6,
            margin: const EdgeInsets.only(top: 8, right: 12),
            decoration: BoxDecoration(
              color: kPrimaryColor,
              shape: BoxShape.circle,
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppInfoCard(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(kDefaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "App Information",
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: kDefaultPadding),
            _buildInfoRow(context, "Developer", "Recipe Calculator Team"),
            _buildInfoRow(context, "Platform", "Flutter"),
            _buildInfoRow(context, "Database", "SQLite (Offline)"),
            _buildInfoRow(context, "Security", "PIN + Biometric"),
            _buildInfoRow(context, "Backup", "Local Encrypted Files"),
            const SizedBox(height: kDefaultPadding),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(kDefaultPadding),
              decoration: BoxDecoration(
                color: kPrimaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(kDefaultRadius),
              ),
              child: Text(
                "© 2024 Recipe Calculator Pro. All rights reserved.\n\n"
                "This app is designed for professional recipe management and calculation. "
                "Keep your recipes secure and maintain consistent quality across all batches.",
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }
}
