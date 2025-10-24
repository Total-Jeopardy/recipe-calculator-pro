// lib/presentation/views/screens/security_status_view.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_first_app/core/constants/constants.dart';
import 'package:my_first_app/core/security/security_service.dart';

class SecurityStatusView extends ConsumerStatefulWidget {
  const SecurityStatusView({super.key});

  @override
  ConsumerState<SecurityStatusView> createState() => _SecurityStatusViewState();
}

class _SecurityStatusViewState extends ConsumerState<SecurityStatusView> {
  final SecurityService _securityService = SecurityService();
  Map<String, dynamic>? _securityStatus;
  List<Map<String, dynamic>> _securityLogs = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSecurityData();
  }

  Future<void> _loadSecurityData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final status = await _securityService.getSecurityStatus();
      final logs = await _securityService.getSecurityLogs();
      
      setState(() {
        _securityStatus = status;
        _securityLogs = logs.reversed.toList(); // Most recent first
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading security data: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Security Status'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadSecurityData,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(kDefaultPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSecurityStatusCard(),
                  const SizedBox(height: kDefaultPadding),
                  _buildSecurityLogsCard(),
                ],
              ),
            ),
    );
  }

  Widget _buildSecurityStatusCard() {
    if (_securityStatus == null) return const SizedBox.shrink();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(kDefaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Security Status',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: kDefaultPadding),
            _buildStatusRow(
              'Device ID',
              _securityStatus!['deviceId'] ?? 'Unknown',
              Icons.phone_android,
              null,
            ),
            _buildStatusRow(
              'Session Valid',
              _securityStatus!['sessionValid'] ? 'Yes' : 'No',
              _securityStatus!['sessionValid'] ? Icons.check_circle : Icons.error,
              _securityStatus!['sessionValid'] ? Colors.green : Colors.red,
            ),
            _buildStatusRow(
              'App Integrity',
              _securityStatus!['appTampered'] ? 'Compromised' : 'Secure',
              _securityStatus!['appTampered'] ? Icons.warning : Icons.security,
              _securityStatus!['appTampered'] ? Colors.red : Colors.green,
            ),
            _buildStatusRow(
              'Debug Mode',
              _securityStatus!['debugMode'] ? 'Enabled' : 'Disabled',
              _securityStatus!['debugMode'] ? Icons.bug_report : Icons.check,
              _securityStatus!['debugMode'] ? Colors.orange : Colors.green,
            ),
            _buildStatusRow(
              'Secure PIN',
              _securityStatus!['hasSecurePin'] ? 'Set' : 'Not Set',
              _securityStatus!['hasSecurePin'] ? Icons.lock : Icons.lock_open,
              _securityStatus!['hasSecurePin'] ? Colors.green : Colors.red,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusRow(String label, String value, IconData icon, Color? color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(
            icon,
            color: color ?? Theme.of(context).iconTheme.color,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyLarge,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Flexible(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSecurityLogsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(kDefaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Security Logs',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${_securityLogs.length} entries',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: kDefaultPadding),
            if (_securityLogs.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Text('No security logs available'),
                ),
              )
            else
              ConstrainedBox(
                constraints: const BoxConstraints(
                  maxHeight: 400,
                ),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: _securityLogs.length,
                  itemBuilder: (context, index) {
                    final log = _securityLogs[index];
                    return _buildLogEntry(log);
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogEntry(Map<String, dynamic> log) {
    final timestamp = DateTime.parse(log['timestamp']);
    final event = log['event'] as String;
    final details = log['details'] as Map<String, dynamic>? ?? {};

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: ExpansionTile(
        title: Text(
          event.replaceAll('_', ' ').toUpperCase(),
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          '${timestamp.day}/${timestamp.month}/${timestamp.year} ${timestamp.hour}:${timestamp.minute.toString().padLeft(2, '0')}',
          style: Theme.of(context).textTheme.bodySmall,
          overflow: TextOverflow.ellipsis,
        ),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (details.isNotEmpty) ...[
                  Text(
                    'Details:',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  ...details.entries.map((entry) => Padding(
                    padding: const EdgeInsets.only(left: 8, bottom: 4),
                    child: Text(
                      '${entry.key}: ${entry.value}',
                      style: Theme.of(context).textTheme.bodySmall,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 3,
                    ),
                  )),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}


