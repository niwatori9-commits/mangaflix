import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:manga_kuru/core/url_launcher.dart";
import "package:manga_kuru/data/provider/update_history_provider.dart";
import "package:manga_kuru/data/provider/favorite_provider.dart";
import "package:manga_kuru/ui/widgets/horizontal_manga_section.dart";
import "package:manga_kuru/model/manga.dart";
import "package:manga_kuru/model/publisher.dart";
import "package:manga_kuru/model/update_status.dart";

const _dayLabels = ["月","火","水","木","金","土","日"];

class WeeklyArchivePage extends ConsumerWidget {
  const WeeklyArchivePage({super.key});


  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text(
          "WEEKLY ARCHIVE",
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: 1),
        ),
        centerTitle: true,
      ),
      body: DefaultTabController(
        length: 7,
        initialIndex: DateTime.now().weekday - 1,
        child: Column(
          children: [
            Container(
              color: const Color(0xFF1E1E1E),
              child: TabBar(
                isScrollable: false,
                labelColor: const Color(0xFFE50914),
                unselectedLabelColor: Colors.grey,
                indicatorColor: const Color(0xFFE50914),
                indicatorWeight: 3,
                tabs: List.generate(
                  7,
                  (i) => Tab(
                    child: Text(
                      _dayLabels[i],
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: TabBarView(
                children: List.generate(7, (i) => _DaySnapshot(dayOfWeek: i + 1)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DaySnapshot extends ConsumerWidget {
  final int dayOfWeek;
  const _DaySnapshot({required this.dayOfWeek});

  Publisher _publisherFromName(String name) {
    return Publisher.values.firstWhere(
      (p) => p.displayName == name,
      orElse: () => Publisher.custom,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(updateHistoryProvider);
    final favIds = ref.watch(favoriteIdsProvider);
    final groups = ref.read(updateHistoryProvider.notifier).groupedByPublisher(dayOfWeek);

    if (groups.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.history, size: 48, color: Colors.grey.shade600),
            const SizedBox(height: 12),
            Text(
              "更新履歴がまだありません",
              style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
            ),
          ],
        ),
      );
    }

    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        // Date info
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          child: Row(
            children: [
              Icon(Icons.calendar_today, size: 14, color: Colors.grey.shade600),
              const SizedBox(width: 6),
              Text(
                _dayLabels[dayOfWeek - 1],
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Colors.grey.shade400,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFE50914).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  "${groups.values.fold(0, (s, l) => s + l.length)}",
                  style: const TextStyle(fontSize: 11, color: Color(0xFFE50914), fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
        // Publisher groups
        ...groups.entries.map((entry) {
          final publisherName = entry.key;
          final entries = entry.value;
          final publisher = _publisherFromName(publisherName);
          final mangas = entries.map((e) => Manga(
            id: e.mangaId,
            title: e.title,
            episodeTitle: e.episodeTitle,
            url: e.url,
            imageUrl: e.imageUrl,
            publisher: publisher,
            latestUpdate: e.updatedAt,
            updateStatus: UpdateStatus.updated,
          )).toList();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                margin: const EdgeInsets.fromLTRB(16, 2, 16, 0),
                height: 2,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFE50914), Color(0xFF8B0000), Colors.transparent],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                child: Row(
                  children: [
                    Text(
                      publisherName.toUpperCase(),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.onSurface,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE50914).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        "${mangas.length}",
                        style: const TextStyle(
                          fontSize: 10,
                          color: Color(0xFFE50914),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              HorizontalMangaSection(
                mangas: mangas,
                showNewBadge: false,
                onMangaTap: (manga) => openMangaUrl(context, manga),
              ),
            ],
          );
        }),
      ],
    );
  }
}



