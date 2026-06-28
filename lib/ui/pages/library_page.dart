import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:manga_kuru/core/url_launcher.dart";
import "package:manga_kuru/data/provider/favorite_provider.dart";
import "package:manga_kuru/data/provider/update_provider.dart";
import "package:manga_kuru/model/manga.dart";
import "package:manga_kuru/model/publisher.dart";

class LibraryPage extends ConsumerWidget {
  const LibraryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allUpdatesAsync = ref.watch(allPublisherMangasProvider);
    final favoriteIds = ref.watch(favoriteIdsProvider);
    return Scaffold(
      backgroundColor: const Color(0xFF141414),
      appBar: AppBar(
        backgroundColor: const Color(0xFF141414),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          tooltip: null,
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "LIBRARY",
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            letterSpacing: 1,
          ),
        ),
        elevation: 0,
      ),
      body: allUpdatesAsync.when(
        data: (publisherMap) {
          final publishers = Publisher.values.where(
            (p) => publisherMap.containsKey(p) && publisherMap[p]!.isNotEmpty,
          );
          if (publishers.isEmpty) {
            return const Center(
              child: Text(
                "NO CONTENT",
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 2,
                ),
              ),
            );
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(0, 8, 0, 24),
            children: publishers.map((p) {
              final mangas = publisherMap[p]!;
              return _PublisherLibrarySection(
                publisher: p,
                mangas: mangas,
                favoriteIds: favoriteIds,
              );
            }).toList(),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Padding(
            padding: EdgeInsets.all(48),
            child: Text(e.toString(), style: TextStyle(color: Colors.grey)),
          ),
        ),
      ),
    );
  }
}

class _PublisherLibrarySection extends ConsumerWidget {
  final Publisher publisher;
  final List<Manga> mangas;
  final Set<String> favoriteIds;
  const _PublisherLibrarySection({
    required this.publisher,
    required this.mangas,
    required this.favoriteIds,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (mangas.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Red accent line
        Container(
          margin: const EdgeInsets.fromLTRB(16, 4, 16, 0),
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
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
          child: Row(
            children: [
              Text(
                publisher.displayName.toUpperCase(),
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
        SizedBox(
          height: 260,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: mangas.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final manga = mangas[index];
              final isFav = favoriteIds.contains(manga.id);
              return _LibraryCard(manga: manga, isFavorite: isFav);
            },
          ),
        ),
      ],
    );
  }
}

class _LibraryCard extends ConsumerWidget {
  final Manga manga;
  final bool isFavorite;
  const _LibraryCard({required this.manga, required this.isFavorite});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: () => openMangaUrl(context, manga),
      child: SizedBox(
        width: 140,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.red.withValues(alpha: 0.15),
                    blurRadius: 10,
                    spreadRadius: 0,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: AspectRatio(
                  aspectRatio: 2 / 3,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      _buildThumbnail(),
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: Container(
                          height: 56,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withValues(alpha: 0.7),
                              ],
                            ),
                          ),
                        ),
                      ),
                      // Star button
                      Positioned(
                        top: 4,
                        right: 4,
                        child: GestureDetector(
                          onTap: () => ref
                              .read(favoriteProvider.notifier)
                              .toggleFavorite(manga),
                          behavior: HitTestBehavior.opaque,
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.45),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              isFavorite ? Icons.star : Icons.star_border,
                              color: isFavorite
                                  ? const Color(0xFFFFD700)
                                  : Colors.white.withValues(alpha: 0.8),
                              size: 16,
                            ),
                          ),
                        ),
                      ),
                      if (manga.episodeTitle != null &&
                          manga.episodeTitle!.isNotEmpty)
                        Positioned(
                          bottom: 6,
                          left: 6,
                          right: 6,
                          child: Text(
                            manga.episodeTitle!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              manga.displayTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 12,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThumbnail() {
    final url = manga.displayImageUrl;
    if (url != null) {
      return Image.network(
        url,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _placeholder(),
      );
    }
    return _placeholder();
  }

  Widget _placeholder() {
    return Container(
      color: Colors.grey.shade800,
      child: const Center(
        child: Icon(Icons.auto_stories, color: Color(0xFF555555), size: 28),
      ),
    );
  }
}
