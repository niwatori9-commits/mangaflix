import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:manga_kuru/core/app_version.dart';
import 'package:manga_kuru/core/url_launcher.dart';
import 'package:manga_kuru/data/provider/update_provider.dart';
import 'package:manga_kuru/model/manga.dart';
import 'package:manga_kuru/model/publisher.dart';
import 'package:manga_kuru/ui/pages/favorites_page.dart';
import 'package:manga_kuru/data/provider/source_provider.dart';
import 'package:manga_kuru/data/provider/favorite_provider.dart';
import 'package:manga_kuru/core/url_converter.dart';
import 'package:manga_kuru/ui/pages/settings_page.dart';
import 'package:manga_kuru/data/provider/update_history_provider.dart';
import 'package:manga_kuru/ui/pages/weekly_archive_page.dart';
import 'package:manga_kuru/ui/widgets/publisher_section.dart';
import 'package:manga_kuru/ui/widgets/today_updates_section.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});
  @override
  Widget build(BuildContext context) => const _HomeShell();
}

class _HomeShell extends ConsumerStatefulWidget {
  const _HomeShell();
  @override
  ConsumerState<_HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<_HomeShell> {
  int _currentIndex = 0;
  bool _isRefreshing = false;

  Future<void> _refresh() async {
    setState(() => _isRefreshing = true);
    ref.invalidate(allPublisherMangasProvider);
    ref.invalidate(favoriteUpdatesProvider);
    await Future.delayed(const Duration(milliseconds: 500));
    setState(() => _isRefreshing = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        mini: true,
        backgroundColor: const Color(0xFFE50914),
        onPressed: () => _showAddDialog(context, ref),
        tooltip: null,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      appBar: AppBar(toolbarHeight: 0),
      body: Column(
        children: [
          // Top icon bar
          _TopBar(onRefresh: _refresh, isRefreshing: _isRefreshing),
          // Content area
          Expanded(child: _buildContent()),
          // Bottom nav bar
          _BottomNav(
            currentIndex: _currentIndex,
            onTap: (i) => setState(() => _currentIndex = i),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return IndexedStack(
      index: _currentIndex,
      children: [
        _HomeContent(onRefresh: _refresh),
        const FavoritesPage(),
      ],
    );
  }
}

class _TopBar extends StatelessWidget {
  final VoidCallback onRefresh;
  final bool isRefreshing;
  const _TopBar({required this.onRefresh, required this.isRefreshing});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (isRefreshing)
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          if (!isRefreshing)
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: onRefresh,
              tooltip: null,
            ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: null,
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsPage()),
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  final int currentIndex;
  final void Function(int) onTap;
  const _BottomNav({required this.currentIndex, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            IconButton(
              icon: Icon(currentIndex == 0 ? Icons.home : Icons.home_outlined),
              onPressed: () => onTap(0),
              tooltip: null,
            ),
            IconButton(
              icon: Icon(
                currentIndex == 1 ? Icons.favorite : Icons.favorite_outline,
              ),
              onPressed: () => onTap(1),
              tooltip: null,
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeContent extends ConsumerWidget {
  final VoidCallback onRefresh;
  const _HomeContent({required this.onRefresh});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allUpdatesAsync = ref.watch(allPublisherMangasProvider);
    final favUpdatesAsync = ref.watch(favoriteUpdatesProvider);
    final customUpdatesAsync = ref.watch(customSourceUpdatesProvider);
    return RefreshIndicator(
      onRefresh: () async => onRefresh(),
      child: ListView(
        children: [_buildBody(context, ref, allUpdatesAsync, favUpdatesAsync, customUpdatesAsync)],
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    WidgetRef ref,
    AsyncValue<Map<Publisher, List<Manga>>> allUpdatesAsync,
    AsyncValue<List<Manga>> favUpdatesAsync,
    AsyncValue<List<Manga>> customUpdatesAsync,
  ) {
    return allUpdatesAsync.when(
      data: (publisherMap) {
        final publisherMangas = publisherMap.values.expand((list) => list).toList();
        final customMangas = customUpdatesAsync.whenOrNull(data: (list) => list) ?? [];
        final allMangas = [...publisherMangas, ...customMangas];
        ref.read(updateHistoryProvider.notifier).recordUpdates(allMangas);
        final now = DateTime.now();
        final todayMangas = allMangas
            .where(
              (m) =>
                  m.latestUpdate != null &&
                  now.difference(m.latestUpdate!).inHours < 24,
            )
            .toList();
        final sortedPublishers = Publisher.values.where(
          (p) => publisherMap.containsKey(p) && publisherMap[p]!.isNotEmpty,
        );
        final publisherSections = sortedPublishers
            .map((p) => MapEntry(p, publisherMap[p]!))
            .toList();
        final favoriteIds =
            favUpdatesAsync.whenOrNull(
              data: (list) => list.map((m) => m.id).toSet(),
            ) ??
            {};
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero banner
            if (allMangas.isNotEmpty)
              _HeroBanner(
                mangas: allMangas,
                favoriteIds: ref.watch(favoriteIdsProvider),
                onTap: (manga) => openMangaUrl(context, manga),
                onToggleFavorite: (manga) => ref.read(favoriteProvider.notifier).toggleFavorite(manga),
              ),
            // Today updates section
            if (todayMangas.isNotEmpty)
              TodayUpdatesSection(
                updatedMangas: todayMangas,
                onMangaTap: (manga) => openMangaUrl(context, manga),
              ),
            if (todayMangas.isNotEmpty)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                height: 2,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFE50914), Color(0xFF8B0000), Colors.transparent],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                ),
              ),
            // Weekly Archive
            if (allMangas.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Row(
                  children: [
                    Icon(Icons.history, size: 16, color: Colors.grey.shade500),
                    const SizedBox(width: 6),
                    Text("WEEKLY ARCHIVE", style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.grey.shade400, letterSpacing: 1)),
                    const Spacer(),
                    GestureDetector(
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WeeklyArchivePage())),
                      child: Row(children: [
                        Text("ALL", style: TextStyle(fontSize: 11, color: Color(0xFFE50914), fontWeight: FontWeight.w700)),
                        Icon(Icons.chevron_right, size: 16, color: Color(0xFFE50914)),
                      ]),
                    ),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (final dayLabel in ["月", "火", "水", "木", "金", "土", "日"])
                    GestureDetector(
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WeeklyArchivePage())),
                      child: Container(
                        width: 40, height: 40,
                        decoration: BoxDecoration(color: const Color(0xFF2A2A2A), borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.grey.shade700, width: 1)),
                        child: Center(child: Text(dayLabel, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700))),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                height: 2,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFFE50914),
                      Color(0xFF8B0000),
                      Colors.transparent,
                    ],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                ),
              ),
            // Publisher sections
            ...publisherSections.map(
              (entry) => PublisherSection(
                publisher: entry.key,
                mangas: entry.value,
                isNew: (manga) => favoriteIds.contains(manga.id),
                onMangaTap: (manga) => openMangaUrl(context, manga),
              ),
            ),
            const SizedBox(height: 16),
            // Version footer
            Center(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  AppVersion.buildLabel,
                  style: TextStyle(fontSize: 10, color: Colors.grey.shade400),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(48),
          child: Text(e.toString(), style: TextStyle(color: Colors.grey)),
        ),
      ),
    );
  }
}

class _HeroBanner extends StatelessWidget {
  final List<Manga> mangas;
  final Set<String> favoriteIds;
  final void Function(Manga) onTap;
  final void Function(Manga) onToggleFavorite;
  const _HeroBanner({required this.mangas, this.favoriteIds = const {}, required this.onTap, required this.onToggleFavorite});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hero = mangas[Random(42).nextInt(mangas.length)];
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 0, 0, 8),
      child: GestureDetector(
        onTap: () => onTap(hero),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(0),
          child: SizedBox(
            height: 280,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                _buildHeroImage(hero),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    height: 80,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.4),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    height: 140,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.85),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 24,
                  left: 20,
                  right: 20,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hero.displayTitle,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          shadows: [
                            Shadow(color: Colors.black54, blurRadius: 8),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              hero.publisher.displayName,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          if (hero.episodeTitle != null &&
                              hero.episodeTitle!.isNotEmpty) ...[
                            const SizedBox(width: 8),
                            Text(
                              hero.episodeTitle!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.7),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeroImage(Manga manga) {
    final url = manga.displayImageUrl;
    return url != null
        ? Image.network(url, errorBuilder: (_, _, _) => _placeholder())
        : _placeholder();
  }

  Widget _placeholder() => Container(
    color: const Color(0xFF2A2A2A),
    child: const Center(
      child: Icon(Icons.auto_stories, size: 48, color: Colors.grey),
    ),
  );
}

void _showAddDialog(BuildContext context, WidgetRef ref) {
  final urlCtrl = TextEditingController();
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: const Color(0xFF1E1E1E),
      title: const Text(
        'ADD URL',
        style: TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.w700,
          letterSpacing: 1,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: urlCtrl,
            style: const TextStyle(color: Colors.white, fontSize: 13),
            decoration: InputDecoration(
              hintText: 'URL (paste or type)',
              hintStyle: TextStyle(color: Colors.grey.shade600, fontSize: 12),
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.grey.shade700),
              ),
              focusedBorder: const UnderlineInputBorder(
                borderSide: BorderSide(color: Color(0xFFE50914)),
              ),
              suffixIcon: IconButton(
                icon: Icon(
                  Icons.content_paste,
                  color: Colors.grey.shade400,
                  size: 18,
                ),
                tooltip: null,
                onPressed: () async {
                  final clip = await Clipboard.getData(Clipboard.kTextPlain);
                  if (clip?.text != null) urlCtrl.text = clip!.text!.trim();
                },
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text(
            'CANCEL',
            style: TextStyle(color: Colors.grey, fontSize: 11),
          ),
        ),
        TextButton(
          onPressed: () async {
            final url = urlCtrl.text.trim();
            if (url.isNotEmpty) {
              try {
                final metadata = await UrlConverter.resolve(url);
                ref
                    .read(sourcesProvider.notifier)
                    .add(
                      metadata.originalUrl,
                      metadata.feedUrl,
                      metadata.title,
                    );
              } catch (e) {
                ref.read(sourcesProvider.notifier).add(url, url, url);
              }
            }
            if (ctx.mounted) Navigator.pop(ctx);
          },
          child: const Text(
            'ADD',
            style: TextStyle(
              color: Color(0xFFE50914),
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ),
  );
}


