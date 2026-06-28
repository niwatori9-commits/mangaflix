import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:manga_kuru/core/url_launcher.dart";
import "package:manga_kuru/data/provider/favorite_provider.dart";
import "package:manga_kuru/model/manga.dart";
import "package:manga_kuru/model/publisher.dart";

class PublisherAllViewPage extends ConsumerStatefulWidget {
  final Publisher publisher;
  final List<Manga> mangas;
  const PublisherAllViewPage({
    super.key,
    required this.publisher,
    required this.mangas,
  });
  @override
  ConsumerState<PublisherAllViewPage> createState() =>
      _PublisherAllViewPageState();
}

class _PublisherAllViewPageState extends ConsumerState<PublisherAllViewPage> {
  late List<Manga> _sortedMangas;
  int _sortIndex = 0;

  @override
  void initState() {
    super.initState();
    _sortedMangas = List.from(widget.mangas);
    _sortByLatest();
  }

  void _sortByLatest() {
    _sortedMangas.sort((a, b) {
      final aDate = a.latestUpdate ?? DateTime(2000);
      final bDate = b.latestUpdate ?? DateTime(2000);
      return bDate.compareTo(aDate);
    });
  }

  void _sortByAZ() {
    _sortedMangas.sort((a, b) => a.displayTitle.compareTo(b.displayTitle));
  }

  void _onSortChanged(int index) {
    setState(() {
      _sortIndex = index;
      if (index == 0) {
        _sortByLatest();
      } else {
        _sortByAZ();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF141414),
      appBar: AppBar(
        backgroundColor: const Color(0xFF141414),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          tooltip: null,
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            Text(
              widget.publisher.displayName,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                "${widget.mangas.length}",
                style: TextStyle(
                  color: Colors.grey.shade400,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        elevation: 0,
      ),
      body: Column(
        children: [
          _SortBar(sortIndex: _sortIndex, onChanged: _onSortChanged),
          Expanded(child: _buildGrid()),
        ],
      ),
    );
  }

  Widget _buildGrid() {
    final favoriteIds = ref.watch(favoriteIdsProvider);
    if (_sortedMangas.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.auto_stories, size: 48, color: Colors.grey.shade700),
            const SizedBox(height: 12),
            Text(
              "NO CONTENT",
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 14,
                fontWeight: FontWeight.w600,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth > 600
            ? 4
            : (constraints.maxWidth > 400 ? 3 : 2);
        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            mainAxisSpacing: 10,
            crossAxisSpacing: 8,
            childAspectRatio: 2.0 / 3.0,
          ),
          itemCount: _sortedMangas.length,
          itemBuilder: (context, index) {
            final manga = _sortedMangas[index];
            final isNew =
                manga.latestUpdate != null &&
                DateTime.now().difference(manga.latestUpdate!).inHours < 24;
            return _MangaflixGridTile(
              manga: manga,
              isNew: isNew,
              isFavorite: favoriteIds.contains(manga.id),
              onTap: () => openMangaUrl(context, manga),
              onToggleFavorite: () =>
                  ref.read(favoriteProvider.notifier).toggleFavorite(manga),
            );
          },
        );
      },
    );
  }
}

class _SortBar extends StatelessWidget {
  final int sortIndex;
  final void Function(int) onChanged;
  const _SortBar({required this.sortIndex, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final options = ["LATEST", "A-Z"];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: List.generate(options.length, (index) {
          final isSelected = sortIndex == index;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => onChanged(index),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFFE50914)
                      : Colors.white.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  options[index],
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.grey.shade400,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _MangaflixGridTile extends StatelessWidget {
  final Manga manga;
  final bool isNew;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback? onToggleFavorite;
  const _MangaflixGridTile({
    required this.manga,
    required this.isNew,
    required this.isFavorite,
    required this.onTap,
    this.onToggleFavorite,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                boxShadow: [
                  BoxShadow(
                    color: const Color(
                      0xFFE50914,
                    ).withValues(alpha: isNew ? 0.2 : 0.08),
                    blurRadius: isNew ? 12 : 6,
                    spreadRadius: 0,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _buildThumbnail(),
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: Container(
                        height: 40,
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Colors.transparent, Color(0xCC141414)],
                          ),
                        ),
                      ),
                    ),
                    if (isNew)
                      Positioned(
                        top: 6,
                        left: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary,
                            borderRadius: BorderRadius.circular(3),
                          ),
                          child: const Text(
                            "NEW",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                              height: 1.1,
                            ),
                          ),
                        ),
                      ),
                    // Favorite button top-right
                    Positioned(
                      top: 4,
                      right: 4,
                      child: GestureDetector(
                        onTap: onToggleFavorite,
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
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 1),
          if (manga.episodeTitle != null && manga.episodeTitle!.isNotEmpty)
            Text(
              manga.episodeTitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: Colors.grey.shade500, fontSize: 10),
            ),
        ],
      ),
    );
  }

  Widget _buildThumbnail() {
    final imageUrl = manga.displayImageUrl;
    if (imageUrl != null && imageUrl.isNotEmpty) {
      return Image.network(
        imageUrl,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (context, error, stackTrace) => _placeholder(),
      );
    }
    return _placeholder();
  }

  Widget _placeholder() {
    return Container(
      color: const Color(0xFF2A2A2A),
      child: const Center(
        child: Icon(Icons.auto_stories, color: Color(0xFF555555), size: 28),
      ),
    );
  }
}
