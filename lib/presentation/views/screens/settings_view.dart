import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_first_app/core/constants/constants.dart';
import 'package:my_first_app/presentation/viewmodels/providers.dart';
import 'package:my_first_app/presentation/viewmodels/settings_viewmodel.dart';
import 'package:my_first_app/presentation/views/screens/master_recipe_view.dart';
import 'package:my_first_app/presentation/views/screens/product_manager_view.dart';
import 'package:my_first_app/presentation/views/screens/backup_restore_view.dart';
import 'package:my_first_app/presentation/views/screens/help_about_view.dart';
import 'package:my_first_app/presentation/views/screens/security_status_view.dart';
import 'package:my_first_app/core/security/session_manager.dart';

class SettingsView extends ConsumerWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsState = ref.watch(settingsViewModelProvider);
    final settingsNotifier = ref.read(settingsViewModelProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text("Recipe Calculator Settings"), centerTitle: true),
      body: settingsState.isLoading
          ? const Center(child: CircularProgressIndicator())
          : settingsState.error != null
          ? Center(child: Text("Error: ${settingsState.error}"))
          : LayoutBuilder(
              builder: (context, constraints) {
                final isSmallScreen = constraints.maxWidth < 400;
                final padding = isSmallScreen ? kDefaultPadding * 0.5 : kDefaultPadding;
                
                return SingleChildScrollView(
                  padding: EdgeInsets.all(padding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  // General Settings
                  _buildSectionTitle(context, "General"),
                  _buildSettingCard(
                    context,
                    children: [
                      _buildSliderSetting(
                        context,
                        label: "Alpha (Adjustment Sensitivity)",
                        value: settingsState.alpha,
                        min: 0.01,
                        max: 0.5,
                        divisions: 49,
                        onChanged: settingsNotifier.setAlpha,
                        displayValue: settingsState.alpha.toStringAsFixed(2),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: kDefaultPadding),
                        child: Text(
                          "Controls how much recent batch adjustments influence the master formula. Higher values = more responsive to changes, lower values = more stable.",
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).textTheme.bodySmall?.color?.withOpacity(0.7),
                          ),
                        ),
                      ),
                      _buildSliderSetting(
                        context,
                        label: "Max Deviation Cap (%)",
                        value: settingsState.maxDeviationCap,
                        min: 0.0,
                        max: 100.0,
                        divisions: 100,
                        onChanged: settingsNotifier.setMaxDeviationCap,
                        displayValue:
                            "${settingsState.maxDeviationCap.toStringAsFixed(0)}%",
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: kDefaultPadding),
                        child: Text(
                          "Maximum allowed percentage difference between calculated and adjusted values. Helps maintain recipe consistency and catch potential errors.",
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).textTheme.bodySmall?.color?.withOpacity(0.7),
                          ),
                        ),
                      ),
                      _buildToggleSetting(
                        context,
                        label: "Use Milliliters (ml)",
                        value: settingsState.useMilliliters,
                        onChanged: settingsNotifier.toggleUseMilliliters,
                      ),
                    ],
                  ),
                  const SizedBox(height: kDefaultPadding),

                  // Data & Security
                  _buildSectionTitle(context, "Data & Security"),
                  _buildSettingCard(
                    context,
                    children: [
                      _buildButtonSetting(
                        context,
                        label: "Master Recipe Manager",
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const MasterRecipeView(),
                            ),
                          );
                        },
                      ),
                      _buildButtonSetting(
                        context,
                        label: "Product Manager",
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const ProductManagerView(),
                            ),
                          );
                        },
                      ),
                      _buildToggleSetting(
                        context,
                        label: "Auto Backup Enabled",
                        value: settingsState.autoBackupEnabled,
                        onChanged: settingsNotifier.toggleAutoBackup,
                      ),
                      _buildButtonSetting(
                        context,
                        label: "Manage PIN",
                        onTap: () =>
                            _showPinManagementDialog(context, settingsNotifier),
                      ),
                      _buildButtonSetting(
                        context,
                        label: "Security Status",
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const SecurityStatusView(),
                            ),
                          );
                        },
                      ),
                      _buildButtonSetting(
                        context,
                        label: "Backup / Restore Data",
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const BackupRestoreView(),
                            ),
                          );
                        },
                      ),
                      _buildButtonSetting(
                        context,
                        label: "Logout",
                        onTap: () async {
                          await SessionManager().manualLogout(context);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: kDefaultPadding),

                  // About
                  _buildSectionTitle(context, "About"),
                  _buildSettingCard(
                    context,
                    children: [
                      _buildInfoSetting(context, "Version", "1.0.0"),
                      _buildButtonSetting(
                        context,
                        label: "Help & Support",
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const HelpAboutView(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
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

  Widget _buildSettingCard(
    BuildContext context, {
    required List<Widget> children,
  }) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: kDefaultPadding / 2),
        child: Column(
          children: children.map((child) {
            return Column(
              children: [
                child,
                if (child != children.last)
                  Divider(
                    indent: kDefaultPadding,
                    endIndent: kDefaultPadding,
                    color: Theme.of(context).dividerColor.withOpacity(0.5),
                  ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildSliderSetting(
    BuildContext context, {
    required String label,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required ValueChanged<double> onChanged,
    required String displayValue,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: kDefaultPadding,
        vertical: kDefaultPadding / 2,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: Theme.of(context).textTheme.bodyLarge),
              Text(
                displayValue,
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          Slider(
            value: value,
            min: min,
            max: max,
            divisions: divisions,
            onChanged: onChanged,
            activeColor: Theme.of(context).colorScheme.primary,
          ),
        ],
      ),
    );
  }

  Widget _buildToggleSetting(
    BuildContext context, {
    required String label,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: kDefaultPadding,
        vertical: kDefaultPadding / 2,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyLarge),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: Theme.of(context).colorScheme.primary,
          ),
        ],
      ),
    );
  }

  Widget _buildButtonSetting(
    BuildContext context, {
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: kDefaultPadding,
          vertical: kDefaultPadding,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: Theme.of(context).textTheme.bodyLarge),
            Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: Theme.of(
                context,
              ).textTheme.bodyLarge?.color?.withOpacity(0.6),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoSetting(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: kDefaultPadding,
        vertical: kDefaultPadding / 2,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyLarge),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Theme.of(
                context,
              ).textTheme.bodyLarge?.color?.withOpacity(0.6),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showPinManagementDialog(
    BuildContext context,
    SettingsViewModel notifier,
  ) async {
    final TextEditingController oldPinController = TextEditingController();
    final TextEditingController newPinController = TextEditingController();
    final TextEditingController confirmPinController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Change PIN"),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: oldPinController,
                keyboardType: TextInputType.number,
                obscureText: true,
                maxLength: 6,
                decoration: const InputDecoration(
                  labelText: "Current PIN",
                  hintText: "Enter current 6-digit PIN",
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Current PIN cannot be empty";
                  }
                  if (value.length < 6 || int.tryParse(value) == null) {
                    return "PIN must be at least 6 digits";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: newPinController,
                keyboardType: TextInputType.number,
                obscureText: true,
                maxLength: 6,
                decoration: const InputDecoration(
                  labelText: "New PIN",
                  hintText: "Enter new 6-digit PIN",
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "New PIN cannot be empty";
                  }
                  if (value.length < 6 || int.tryParse(value) == null) {
                    return "PIN must be at least 6 digits";
                  }
                  if (value == oldPinController.text) {
                    return "New PIN must be different from current PIN";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: confirmPinController,
                keyboardType: TextInputType.number,
                obscureText: true,
                maxLength: 6,
                decoration: const InputDecoration(
                  labelText: "Confirm New PIN",
                  hintText: "Re-enter new PIN",
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Please confirm your new PIN";
                  }
                  if (value != newPinController.text) {
                    return "PINs do not match";
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState?.validate() ?? false) {
                Navigator.of(context).pop(true);
              }
            },
            child: const Text("Change PIN"),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final success = await notifier.updatePin(oldPinController.text, newPinController.text);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              success ? "PIN changed successfully!" : "Failed to change PIN. Please check your current PIN.",
            ),
            backgroundColor: success ? Colors.green : Colors.red,
          ),
        );
      }
    }
  }
}
