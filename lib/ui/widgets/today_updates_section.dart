import 'package:flutter/material.dart';
import 'package:manga_kuru/model/manga.dart';
import 'package:manga_kuru/ui/widgets/netflix_card.dart';

class TodayUpdatesSection extends StatelessWidget {
  final List<Manga> updatedMangas;
  final void Function(Manga)? onMangaTap;
  const TodayUpdatesSection({super.key, required this.updatedMangas, this.onMangaTap});

  @override
  Widget build(BuildContext context) {
    if (updatedMangas.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: Row(children: [
          Icon(Icons.trending_up, size: 18, color: theme.colorScheme.primary),
          const SizedBox(width: 6),
          Text("Today's Updates",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: theme.colorScheme.onSurface),
          ),
          const Spacer(),
          Text('${updatedMangas.length}',
            style: TextStyle(fontSize: 12, color: theme.colorScheme.onSurfaceVariant),
          ),
        ]),
      ),
      SizedBox(
        height: 260,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: updatedMangas.length,
          separatorBuilder: (_, __) => const SizedBox(width: 10),
          itemBuilder: (context, index) {
            final manga = updatedMangas[index];
            return NetflixCard(manga: manga, width: 140, showNewBadge: true,
              onTap: onMangaTap != null ? () => onMangaTap!(manga) : null,
            );
          },
        ),
      ),
    ]);
  }
}
