// lib/views/home_view.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_first_app/core/constants/constants.dart';
import 'package:my_first_app/presentation/viewmodels/home_viewmodel.dart';
import 'package:my_first_app/presentation/viewmodels/providers.dart';
import 'package:my_first_app/presentation/views/screens/batch_history_view.dart';
import 'package:my_first_app/presentation/views/screens/new_batch.dart';
import 'package:my_first_app/presentation/views/screens/settings_view.dart'; // Added

class HomeView extends ConsumerWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch the provider to get the list of flavors
    final flavors = ref.watch(homeViewModelProvider);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: const Icon(Icons.history_rounded),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => BatchHistoryView()),
            );
          },
        ),
        title: Text(
          "Recipe Calculator Pro - Select Recipe",
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const SettingsView()));
            },
          ),
        ],
      ),
      // 2. Use a responsive layout
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isSmallScreen = constraints.maxWidth < 400;
          final padding = isSmallScreen ? kDefaultPadding * 0.5 : kDefaultPadding;
          
          return ListView.builder(
            padding: EdgeInsets.all(padding),
            itemCount: flavors.length,
            itemBuilder: (context, index) {
              final flavor = flavors[index];
              // 3. Return our new _FlavorCard for each flavor
              return _FlavorCard(
                flavor: flavor,
                onTap: () {
                  // 4. This navigates to the NewBatchView
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      // Pass the flavor's name to the new view
                      builder: (_) => NewBatchView(flavorName: flavor.name),
                    ),
                  );
                },
                isSmallScreen: isSmallScreen,
              );
            },
          );
        },
      ),
    );
  }
}

// 5. This is the new _FlavorCard widget with gradients and layout fix
class _FlavorCard extends StatelessWidget {
  const _FlavorCard({
    required this.flavor, 
    required this.onTap,
    this.isSmallScreen = false,
  });

  final Flavor flavor;
  final VoidCallback onTap;
  final bool isSmallScreen;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      margin: EdgeInsets.symmetric(
        vertical: isSmallScreen ? 4.0 : 8.0,
        horizontal: isSmallScreen ? 2.0 : 0.0,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(kDefaultRadius),
      ),
      // This makes the gradient respect the rounded corners
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          // Use BoxDecoration to create the gradient
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                flavor.startColor,
                flavor.endColor,
              ], // Use gradient colors
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          // Set a minimum height but allow it to grow (fixes overflow)
          constraints: BoxConstraints(
            minHeight: isSmallScreen ? 100 : 140,
          ),
          padding: EdgeInsets.all(
            isSmallScreen ? kDefaultPadding : kDefaultPadding * 1.5,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Use the icon from the viewmodel
              Icon(
                flavor.icon, 
                size: isSmallScreen ? 36 : 48, 
                color: Colors.white,
              ),
              SizedBox(height: isSmallScreen ? 8 : 12),
              // Flavor Name
              Text(
                flavor.name,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: isSmallScreen ? 18 : null,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
