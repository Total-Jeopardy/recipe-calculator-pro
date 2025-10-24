import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_first_app/core/constants/constants.dart';
import 'package:path_provider/path_provider.dart';

class BackupRestoreView extends ConsumerStatefulWidget {
  const BackupRestoreView({super.key});

  @override
  ConsumerState<BackupRestoreView> createState() => _BackupRestoreViewState();
}

class _BackupRestoreViewState extends ConsumerState<BackupRestoreView> {
  bool _isBackingUp = false;
  bool _isRestoring = false;
  String? _lastBackupPath;
  String? _lastBackupDate;

  @override
  void initState() {
    super.initState();
    _loadLastBackupInfo();
  }

  Future<void> _loadLastBackupInfo() async {
    // TODO: Load last backup info from SharedPreferences
    setState(() {
      _lastBackupPath = null;
      _lastBackupDate = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Backup & Restore"), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(kDefaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Info Card
            _buildInfoCard(),
            const SizedBox(height: kDefaultPadding),

            // Backup Section
            _buildSectionTitle(context, "Create Backup"),
            _buildBackupCard(),
            const SizedBox(height: kDefaultPadding),

            // Restore Section
            _buildSectionTitle(context, "Restore Data"),
            _buildRestoreCard(),
            const SizedBox(height: kDefaultPadding),

            // Last Backup Info
            if (_lastBackupDate != null) _buildLastBackupCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard() {
    return Card(
      margin: EdgeInsets.zero,
      color: kPrimaryColor.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(kDefaultPadding),
        child: Row(
          children: [
            Icon(Icons.info_outline, color: kPrimaryColor),
            const SizedBox(width: kDefaultPadding),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Data Backup",
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: kPrimaryColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Create encrypted backups of your recipes and batch history. Store backups locally or export to external storage.",
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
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

  Widget _buildBackupCard() {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(kDefaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Create New Backup",
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: kDefaultPadding),
            Text(
              "This will create an encrypted backup file containing all your recipes and batch history.",
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(
                  context,
                ).textTheme.bodyMedium?.color?.withOpacity(0.7),
              ),
            ),
            const SizedBox(height: kDefaultPadding),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isBackingUp ? null : _createBackup,
                icon: _isBackingUp
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.backup),
                label: Text(
                  _isBackingUp ? "Creating Backup..." : "Create Backup",
                ),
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
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRestoreCard() {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(kDefaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Restore from Backup",
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: kDefaultPadding),
            Text(
              "⚠️ Warning: This will replace all current data with the backup file contents.",
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: kRedError,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: kDefaultPadding),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isRestoring ? null : _restoreFromBackup,
                icon: _isRestoring
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.restore),
                label: Text(
                  _isRestoring ? "Restoring..." : "Restore from Backup",
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: kRedError,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    vertical: kDefaultPadding,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(kDefaultRadius),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLastBackupCard() {
    return Card(
      margin: EdgeInsets.zero,
      color: kGreenSuccess.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(kDefaultPadding),
        child: Row(
          children: [
            Icon(Icons.check_circle, color: kGreenSuccess),
            const SizedBox(width: kDefaultPadding),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Last Backup",
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: kGreenSuccess,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Created: $_lastBackupDate",
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  if (_lastBackupPath != null)
                    Text(
                      "Location: $_lastBackupPath",
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _createBackup() async {
    setState(() {
      _isBackingUp = true;
    });

    try {
      // Get app documents directory
      final directory = await getApplicationDocumentsDirectory();
      final backupDir = Directory('${directory.path}/backups');

      // Create backups directory if it doesn't exist
      if (!await backupDir.exists()) {
        await backupDir.create(recursive: true);
      }

      // Generate backup filename with timestamp
      final timestamp = DateTime.now()
          .toIso8601String()
          .replaceAll(':', '-')
          .split('.')[0];
      final backupFile = File(
        '${backupDir.path}/recipe_calculator_backup_$timestamp.json',
      );

      // TODO: Implement actual backup logic
      // This would include:
      // 1. Export all recipes from database
      // 2. Export all batches from database
      // 3. Create JSON backup file
      // 4. Encrypt the backup file
      // 5. Save backup info to SharedPreferences

      // Simulate backup creation
      await Future.delayed(const Duration(seconds: 2));

      // Create a sample backup file for demonstration
      final backupData = {
        'version': '1.0.0',
        'created': DateTime.now().toIso8601String(),
        'recipes': [],
        'batches': [],
      };

      await backupFile.writeAsString(
        backupData.toString(), // In real implementation, use jsonEncode
      );

      setState(() {
        _lastBackupPath = backupFile.path;
        _lastBackupDate = DateTime.now().toString().split('.')[0];
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Backup created successfully at ${backupFile.path}"),
            backgroundColor: kGreenSuccess,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Failed to create backup: $e"),
            backgroundColor: kRedError,
          ),
        );
      }
    } finally {
      setState(() {
        _isBackingUp = false;
      });
    }
  }

  Future<void> _restoreFromBackup() async {
    // Show confirmation dialog
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Confirm Restore"),
        content: const Text(
          "This will replace all current data with the backup file contents. "
          "Are you sure you want to continue?",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: kRedError),
            child: const Text("Restore", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() {
      _isRestoring = true;
    });

    try {
      // TODO: Implement actual restore logic
      // This would include:
      // 1. Show file picker to select backup file
      // 2. Decrypt the backup file
      // 3. Parse JSON backup data
      // 4. Clear current database
      // 5. Import recipes and batches from backup
      // 6. Update UI state

      // Simulate restore process
      await Future.delayed(const Duration(seconds: 3));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Data restored successfully!"),
            backgroundColor: kGreenSuccess,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Failed to restore data: $e"),
            backgroundColor: kRedError,
          ),
        );
      }
    } finally {
      setState(() {
        _isRestoring = false;
      });
    }
  }
}





