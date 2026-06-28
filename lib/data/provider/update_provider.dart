import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:manga_kuru/data/provider/repository_provider.dart';
import 'package:manga_kuru/model/manga.dart';
import 'package:manga_kuru/data/provider/settings_provider.dart';
import 'package:manga_kuru/model/publisher.dart';

final allPublisherMangasProvider = FutureProvider<Map<Publisher, List<Manga>>>((
  ref,
) async {
  final repository = ref.watch(mangaRepositoryProvider);
  final settings = ref.watch(settingsProvider);
  final result = await repository.fetchUpdatesByPublisher();
  if (settings.enabledPublishers.isEmpty) return {};
  return Map.fromEntries(
    result.entries.where((e) => settings.enabledPublishers.contains(e.key)),
  );
});

final favoriteUpdatesProvider = FutureProvider<List<Manga>>((ref) async {
  final repository = ref.watch(mangaRepositoryProvider);
  ref.watch(settingsProvider);
  return repository.checkFavoriteUpdates();
});
