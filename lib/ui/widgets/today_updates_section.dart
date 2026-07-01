import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:manga_kuru/data/provider/favorite_provider.dart';
import 'package:manga_kuru/model/manga.dart';
import 'package:manga_kuru/ui/widgets/horizontal_manga_section.dart';
import 'package:manga_kuru/ui/widgets/info_button.dart';

class TodayUpdatesSection extends ConsumerWidget {
  final String? infoMessage;
  final String title;
  final List<Manga> updatedMangas;
  final void Function(Manga)? onMangaTap;
  const TodayUpdatesSection({
    super.key,
    required this.updatedMangas,
    this.title = "TODAY\'S UPDATES",
    this.infoMessage,
    this.onMangaTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (updatedMangas.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(
            children: [
              Icon(Icons.trending_up, size: 20, color: const Color(0xFFE50914)),
              const SizedBox(width: 6),
              Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFFE50914), letterSpacing: 1)),
              if (infoMessage != null)
                InfoButton(title: title, message: infoMessage!),
              const Spacer(),
              Text('${updatedMangas.length}', style: TextStyle(fontSize: 12, color: Colors.grey.shade500, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
        Container(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 4), height: 2,
          decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFFE50914), Color(0xFF8B0000), Colors.transparent], begin: Alignment.centerLeft, end: Alignment.centerRight)),
        ),
        HorizontalMangaSection(
          mangas: updatedMangas,
          showNewBadge: true,
          onMangaTap: onMangaTap != null
              ? (manga) {
                  onMangaTap!(manga);
                }
              : null,
        ),
      ],
    );
  }
}
