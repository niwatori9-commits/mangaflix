import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:manga_kuru/core/app_version.dart';
import 'package:manga_kuru/data/provider/source_provider.dart';
import 'package:manga_kuru/model/publisher.dart';
import 'package:manga_kuru/data/provider/settings_provider.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final sources = ref.watch(sourcesProvider);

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

          // All Sources section
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
            child: Text(
              'Sources',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
            ),
          ),
          for (final source in sources)
            ListTile(
              dense: true,
              title: Text(source.title, style: const TextStyle(fontSize: 13)),
              subtitle: Text(
                source.url,
                style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 36,
                    height: 36,
                    child: Switch(
                      value: source.enabled,
                      onChanged: (v) =>
                          ref.read(sourcesProvider.notifier).toggle(source.id),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ),
                  if (!source.isBuiltin)
                    IconButton(
                      icon: Icon(
                        Icons.delete_outline,
                        size: 18,
                        color: Colors.red.shade400,
                      ),
                      tooltip: null,
                      onPressed: () =>
                          ref.read(sourcesProvider.notifier).remove(source.id),
                    ),
                ],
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
                'v${entry.version} (${entry.date})',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: entry.changes
                    .map(
                      (c) =>
                          Text('  - $c', style: const TextStyle(fontSize: 11)),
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
