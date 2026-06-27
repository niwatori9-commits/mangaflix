import 'package:flutter/material.dart';
import 'package:manga_kuru/model/manga.dart';
import 'package:manga_kuru/model/publisher.dart';
import 'package:manga_kuru/ui/pages/publisher_all_view_page.dart';
import 'package:manga_kuru/ui/widgets/netflix_card.dart';

class PublisherSection extends StatelessWidget {
  final Publisher publisher;
  final List<Manga> mangas;
  final bool Function(Manga)? isNew;
  final void Function(Manga)? onMangaTap;
  const PublisherSection({
    super.key, required this.publisher, required this.mangas,
    this.isNew, this.onMangaTap,
  });

  @override
  Widget build(BuildContext context) {
    if (mangas.isEmpty) return const SizedBox.shrink();
    final displayMangas = mangas.take(10).toList();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
        child: Row(children: [
          Text('${mangas.length}', style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
          const Spacer(),
          if (mangas.length > 10)
            IconButton(
              icon: const Icon(Icons.chevron_right),
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(
                  builder: (_) => PublisherAllViewPage(
                    publisher: publisher, mangas: mangas,
                  ),
                ));
              },
              tooltip: null,
            ),
        ]),
      ),
      SizedBox(
        height: 230,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: displayMangas.length,
          separatorBuilder: (_, __) => const SizedBox(width: 10),
          itemBuilder: (context, index) {
            final manga = displayMangas[index];
            final isNewManga = isNew?.call(manga) ?? false;
            return NetflixCard(
              manga: manga, width: 180,
              showNewBadge: isNewManga,
              onTap: onMangaTap != null ? () => onMangaTap!(manga) : null,
            );
          },
        ),
      ),
    ]);
  }
}
