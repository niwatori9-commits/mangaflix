import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:manga_kuru/data/provider/repository_provider.dart';
import 'package:manga_kuru/model/manga.dart';
import 'package:manga_kuru/model/publisher.dart';

final allPublisherMangasProvider = FutureProvider<Map<Publisher, List<Manga>>>((ref) async {
  final repository = ref.watch(mangaRepositoryProvider);
  return repository.fetchUpdatesByPublisher();
});

final favoriteUpdatesProvider = FutureProvider<List<Manga>>((ref) async {
  final repository = ref.watch(mangaRepositoryProvider);
  return repository.checkFavoriteUpdates();
});
