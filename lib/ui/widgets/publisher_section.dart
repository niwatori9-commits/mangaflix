import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:manga_kuru/model/manga.dart';
import 'package:manga_kuru/model/publisher.dart';
import 'package:manga_kuru/data/provider/favorite_provider.dart';
import 'package:manga_kuru/ui/pages/publisher_all_view_page.dart';
import 'package:manga_kuru/ui/widgets/netflix_card.dart';

class PublisherSection extends ConsumerWidget {
  final Publisher publisher;
  final List<Manga> mangas;
  final bool Function(Manga)? isNew;
  final void Function(Manga)? onMangaTap;
  const PublisherSection({
    super.key,
    required this.publisher,
    required this.mangas,
    this.isNew,
    this.onMangaTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (mangas.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final favoriteIds = ref.watch(favoriteIdsProvider);
    final displayMangas = mangas.take(10).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Red accent line
        Container(
          margin: const EdgeInsets.fromLTRB(16, 2, 16, 0),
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
                  '${mangas.length}',
                  style: const TextStyle(
                    fontSize: 10,
                    color: Color(0xFFE50914),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Spacer(),
              if (mangas.length > 10)
                IconButton(
                  icon: Icon(
                    Icons.chevron_right,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PublisherAllViewPage(
                          publisher: publisher,
                          mangas: mangas,
                        ),
                      ),
                    );
                  },
                  tooltip: null,
                ),
            ],
          ),
        ),
        SizedBox(
          height: 260,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: displayMangas.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final manga = displayMangas[index];
              final isNewManga = isNew?.call(manga) ?? false;
              return NetflixCard(
                manga: manga,
                width: 140,
                showNewBadge: isNewManga,
                isFavorite: favoriteIds.contains(manga.id),
                onToggleFavorite: () =>
                    ref.read(favoriteProvider.notifier).toggleFavorite(manga),
                onTap: onMangaTap != null ? () => onMangaTap!(manga) : null,
              );
            },
          ),
        ),
      ],
    );
  }
}
