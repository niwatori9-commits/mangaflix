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
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SizedBox(
        height: 230,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: updatedMangas.length,
          separatorBuilder: (_, __) => const SizedBox(width: 10),
          itemBuilder: (context, index) {
            final manga = updatedMangas[index];
            return NetflixCard(
              manga: manga, width: 180, showNewBadge: true,
              onTap: onMangaTap != null ? () => onMangaTap!(manga) : null,
            );
          },
        ),
      ),
    ]);
  }
}
