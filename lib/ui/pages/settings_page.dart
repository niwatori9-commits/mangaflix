import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:manga_kuru/core/app_version.dart';
import 'package:manga_kuru/model/publisher.dart';
import 'package:manga_kuru/data/provider/settings_provider.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('')),
      body: ListView(
        children: [
          const SizedBox(height: 8),
          // Dark mode toggle
          SwitchListTile(
            title: const Text(
              '\u2606 Dark mode',
              style: TextStyle(fontSize: 14),
            ),
            value: settings.isDarkMode,
            onChanged: (v) =>
                ref.read(settingsProvider.notifier).toggleDarkMode(),
            dense: true,
          ),
          const Divider(),
          // Publisher toggles
          ...Publisher.values.map(
            (p) => SwitchListTile(
              title: Text(p.displayName, style: const TextStyle(fontSize: 14)),
              subtitle: Text(
                p.baseUrl,
                style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
              ),
              value: settings.enabledPublishers.contains(p),
              onChanged: (v) =>
                  ref.read(settingsProvider.notifier).togglePublisher(p),
              dense: true,
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.delete_outline, size: 20),
            title: const Text('Clear cache', style: TextStyle(fontSize: 14)),
            onTap: () => ref.read(settingsProvider.notifier).clearCache(),
          ),
          const Divider(),
          // Version info
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Text(
              'Version',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
            ),
          ),
          ListTile(
            dense: true,
            title: Text(
              AppVersion.buildLabel,
              style: const TextStyle(fontSize: 13),
            ),
          ),
          // Changelog
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
            child: Text(
              'Changelog',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
            ),
          ),
          ...AppVersion.changelog.map(
            (entry) => ListTile(
              dense: true,
              title: Text(
                'v ()',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: entry.changes
                    .map(
                      (c) => Text('  - ', style: const TextStyle(fontSize: 11)),
                    )
                    .toList(),
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}
