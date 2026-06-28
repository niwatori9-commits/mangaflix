import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:manga_kuru/data/provider/repository_provider.dart";
import "package:manga_kuru/model/manga.dart";

final favoritesProvider = FutureProvider<List<Manga>>((ref) async {
  final repository = ref.watch(mangaRepositoryProvider);
  return repository.getFavorites();
});

final favoriteIdsProvider = Provider<Set<String>>((ref) {
  final favorites = ref.watch(favoritesProvider).asData?.value ?? [];
  return favorites.map((m) => m.id).toSet();
});

class FavoriteNotifier extends AsyncNotifier<List<Manga>> {
  @override
  Future<List<Manga>> build() async {
    final repository = ref.watch(mangaRepositoryProvider);
    return repository.getFavorites();
  }

  Future<void> addFavorite(Manga manga) async {
    final repository = ref.read(mangaRepositoryProvider);
    await repository.addFavorite(manga);
    ref.invalidateSelf();
  }

  Future<void> removeFavorite(String mangaId) async {
    final repository = ref.read(mangaRepositoryProvider);
    await repository.removeFavorite(mangaId);
    ref.invalidateSelf();
  }

  Future<void> toggleFavorite(Manga manga) async {
    final repository = ref.read(mangaRepositoryProvider);
    final isFav = await repository.isFavorite(manga.id);
    if (isFav) {
      await repository.removeFavorite(manga.id);
    } else {
      await repository.addFavorite(manga);
    }
    ref.invalidateSelf();
  }
}

final favoriteProvider = AsyncNotifierProvider<FavoriteNotifier, List<Manga>>(
  () {
    return FavoriteNotifier();
  },
);
