import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:manga_kuru/core/url_launcher.dart';
import 'package:manga_kuru/data/provider/favorite_provider.dart';
import 'package:manga_kuru/ui/widgets/manga_card.dart';

class FavoritesPage extends ConsumerWidget {
  const FavoritesPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoritesAsync = ref.watch(favoriteProvider);
    return favoritesAsync.when(
      data: (favorites) {
        if (favorites.isEmpty) {
          return const Center(child: Icon(Icons.favorite_border, size: 48, color: Colors.grey));
        }
        return RefreshIndicator(
          onRefresh: () async => ref.invalidate(favoriteProvider),
          child: ListView(
            padding: const EdgeInsets.only(top: 8),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Text('${favorites.length}',
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
              ),
              ...favorites.map((manga) => MangaCard(
                    manga: manga,
                    trailing: IconButton(
                      icon: const Icon(Icons.remove_circle_outline, color: Colors.red, size: 20),
                      onPressed: () => ref.read(favoriteProvider.notifier).removeFavorite(manga.id),
                    ),
                    onTap: () => openMangaUrl(context, manga),
                  )),
            ],
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text(e.toString())),
    );
  }
}
