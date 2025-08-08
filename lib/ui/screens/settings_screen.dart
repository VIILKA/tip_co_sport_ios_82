import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../state/bets_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          _buildSection('Data Management', [
            _buildListTile(
              context,
              'Export Data',
              'Export all tips to JSON file',
              Icons.download,
              () => _exportData(context),
            ),
            _buildListTile(
              context,
              'Clear All Data',
              'Delete all tips permanently',
              Icons.delete_forever,
              () => _showClearDialog(context),
              isDestructive: true,
            ),
          ]),
          _buildSection('App Information', [
            _buildListTile(
              context,
              'Version',
              '1.0.0',
              Icons.info,
              null,
              showTrailing: false,
            ),
            _buildListTile(
              context,
              'About',
              'Tip & Co Sport - Personal Statistics',
              Icons.description,
              () => _showAboutDialog(context),
            ),
          ]),
        ],
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.grey,
            ),
          ),
        ),
        ...children,
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildListTile(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    VoidCallback? onTap, {
    bool isDestructive = false,
    bool showTrailing = true,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: isDestructive
            ? Colors.red
            : Theme.of(context).colorScheme.primary,
      ),
      title: Text(
        title,
        style: TextStyle(color: isDestructive ? Colors.red : null),
      ),
      subtitle: Text(subtitle),
      trailing: showTrailing ? const Icon(Icons.chevron_right) : null,
      onTap: onTap,
    );
  }

  Future<void> _exportData(BuildContext context) async {
    final provider = context.read<BetsProvider>();
    final bets = provider.bets;

    if (bets.isEmpty) {
      _showSnackBar(context, 'No data to export');
      return;
    }

    final data = {
      'exportDate': DateTime.now().toIso8601String(),
      'totalTips': bets.length,
      'tips': bets.map((b) => b.toMap()).toList(),
    };

    final jsonString = jsonEncode(data);
    final fileName =
        'tips_export_${DateTime.now().millisecondsSinceEpoch}.json';

    try {
      final bytes = Uint8List.fromList(utf8.encode(jsonString));
      await Share.shareXFiles([
        XFile.fromData(bytes, name: fileName),
      ], text: 'Tips Export');
    } catch (e) {
      _showSnackBar(context, 'Failed to export data');
    }
  }

  Future<void> _showClearDialog(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Data'),
        content: const Text(
          'This will permanently delete all your tips. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final provider = context.read<BetsProvider>();
      await provider.clearAllBets();
      if (context.mounted) {
        _showSnackBar(context, 'All data cleared');
      }
    }
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('About'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tip & Co Sport',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text('Personal sports tips statistics tracker.'),
            SizedBox(height: 8),
            Text(
              'Track your performance, analyze trends, and improve your strategy.',
            ),
            SizedBox(height: 16),
            Text('Version: 1.0.0'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}
