import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:manga_kuru/core/app_version.dart';
import 'package:manga_kuru/data/provider/source_provider.dart';
import 'package:manga_kuru/model/publisher.dart';
import 'package:manga_kuru/data/provider/settings_provider.dart';
import 'package:manga_kuru/data/source/giga_viewer_source.dart';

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


          // 出版社RSS master toggle
          SwitchListTile(
            title: const Text('\u51fa\u7248\u793eRSS', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
            subtitle: Text('${settings.enabledPublishers.length}\u793e\u3092\u53d6\u5f97\u4e2d', style: TextStyle(fontSize: 11)),
            value: settings.publisherSourcesEnabled,
            onChanged: (v) => ref.read(settingsProvider.notifier).togglePublisherSourcesMaster(v),
            dense: true,
          ),

          // Individual publisher toggles (indented)
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 4, 16, 4),
            child: Text(
              '\u5404\u30b5\u30a4\u30c8\u306eRSS',
              style: TextStyle(fontSize: 11, color: Colors.grey.shade600, fontWeight: FontWeight.w500),
            ),
          ),
          if (settings.publisherSourcesEnabled)
            ...Publisher.values.where((p) => p != Publisher.custom).map(
              (p) => SwitchListTile(
                title: Text(p.displayName, style: const TextStyle(fontSize: 13)),
                subtitle: Text(
                  p.baseUrl,
                  style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                value: settings.enabledPublishers.contains(p),
                onChanged: (v) => ref.read(settingsProvider.notifier).togglePublisher(p),
                dense: true,
                contentPadding: const EdgeInsets.fromLTRB(32, 0, 16, 0),
              ),
            ),
          if (!settings.publisherSourcesEnabled)
            Padding(
              padding: const EdgeInsets.fromLTRB(32, 8, 16, 8),
              child: Text(
                '\u30de\u30b9\u30bf\u30fc\u3092ON\u306b\u3059\u308b\u3068\u5404\u30b5\u30a4\u30c8\u3092\u5207\u308a\u66ff\u3048\u3089\u308c\u307e\u3059',
                style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
              ),
            ),
          const Divider(),

          
          
          // マイRSS master toggle
          SwitchListTile(
            title: const Text('\u30de\u30a4RSS', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
            subtitle: Text('\u203b\u500b\u5225\u3067\u8ffd\u52a0\u3057\u305fRSS\u30bd\u30fc\u30b9', style: TextStyle(fontSize: 11)),
            value: settings.customSourcesEnabled,
            onChanged: (v) => ref.read(settingsProvider.notifier).toggleCustomSourcesMaster(v),
            dense: true,
          ),

          // Individual custom sources (filter out duplicates with built-in publishers)
          if (settings.customSourcesEnabled)
            for (final source in sources.where((s) {
              if (s.isBuiltin) return false;
              // Skip if this source matches a built-in publisher (check url OR feedUrl)
              for (final p in Publisher.values) {
                if (p.baseUrl.isNotEmpty) {
                  if (s.feedUrl.startsWith('${p.baseUrl}/rss') ||
                      s.url.startsWith(p.baseUrl)) {
                    return false;
                  }
                }
              }
              return true;
            }).toList())
              ListTile(
                dense: true,
                title: Text(source.title, style: const TextStyle(fontSize: 13)),
                subtitle: Text(
                  source.url,
                  style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                contentPadding: const EdgeInsets.fromLTRB(32, 0, 16, 0),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 36,
                      height: 36,
                      child: Switch(
                        value: source.enabled,
                        onChanged: (v) => ref.read(sourcesProvider.notifier).toggle(source.id),
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ),
                    if (!source.isBuiltin)
                      IconButton(
                        icon: Icon(Icons.delete_outline, size: 18, color: Colors.red.shade400),
                        tooltip: null,
                        onPressed: () => ref.read(sourcesProvider.notifier).remove(source.id),
                      ),
                  ],
                ),
              ),
          if (!settings.customSourcesEnabled)
            Padding(
              padding: const EdgeInsets.fromLTRB(32, 8, 16, 8),
              child: Text(
                '\u30de\u30b9\u30bf\u30fc\u3092ON\u306b\u3059\u308b\u3068\u500b\u5225RSS\u3092\u5207\u308a\u66ff\u3048\u3089\u308c\u307e\u3059',
                style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
              ),
            ),
const Divider(),

          ListTile(
            leading: const Icon(Icons.bug_report, size: 20, color: Colors.grey),
            title: const Text('接続テスト', style: TextStyle(fontSize: 14)),
            subtitle: Text('各サイトのRSS取得状況を表示', style: TextStyle(fontSize: 10, color: Colors.grey.shade600)),
            onTap: () {
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  backgroundColor: const Color(0xFF1E1E1E),
                  title: const Text('RSS接続状態', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)),
                  content: SizedBox(
                    width: 500, height: 400,
                    child: GigaViewerSource.debugResults.isEmpty
                      ? Center(child: Text('まだ取得実行がありません。ホームで更新を行ってください。', style: TextStyle(color: Colors.grey, fontSize: 12)))
                      : ListView(children: GigaViewerSource.debugResults.entries.map((e) => ListTile(
                          dense: true,
                          title: Text(e.key, style: const TextStyle(color: Colors.white, fontSize: 12)),
                          subtitle: Text(e.value, style: const TextStyle(color: Colors.grey, fontSize: 11)),
                        )).toList()),
                  ),
                  actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CLOSE', style: TextStyle(color: Color(0xFFE50914), fontSize: 11)))],
                ),
              );
            },
          ),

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








