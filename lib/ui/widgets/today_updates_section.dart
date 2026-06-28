import 'package:flutter/material.dart';
import 'package:manga_kuru/model/manga.dart';
import 'package:manga_kuru/ui/widgets/netflix_card.dart';

class TodayUpdatesSection extends StatelessWidget {
  final List<Manga> updatedMangas;
  final void Function(Manga)? onMangaTap;
  const TodayUpdatesSection({
    super.key,
    required this.updatedMangas,
    this.onMangaTap,
  });

  @override
  Widget build(BuildContext context) {
    if (updatedMangas.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(
            children: [
              Icon(Icons.trending_up, size: 20, color: const Color(0xFFE50914)),
              const SizedBox(width: 6),
              Text(
                "TODAY'S UPDATES",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFFE50914),
                  letterSpacing: 1,
                ),
              ),
              const Spacer(),
              Text(
                '${updatedMangas.length}',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade500,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        // Red accent line
        Container(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 4),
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
        SizedBox(
          height: 240,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: updatedMangas.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final manga = updatedMangas[index];
              return NetflixCard(
                manga: manga,
                width: 140,
                showNewBadge: true,
                onTap: onMangaTap != null ? () => onMangaTap!(manga) : null,
              );
            },
          ),
        ),
      ],
    );
  }
}
