import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:manga_kuru/data/provider/repository_provider.dart';
import 'package:manga_kuru/model/manga.dart';
import 'package:manga_kuru/data/provider/settings_provider.dart';
import 'package:manga_kuru/model/publisher.dart';
import 'package:manga_kuru/data/provider/source_provider.dart';
import 'package:manga_kuru/data/source/custom_source_fetcher.dart';

final allPublisherMangasProvider = FutureProvider<Map<Publisher, List<Manga>>>((
  ref,
) async {
  final repository = ref.watch(mangaRepositoryProvider);
  final settings = ref.watch(settingsProvider);
  if (!settings.publisherSourcesEnabled) return {};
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


final customSourceUpdatesProvider = FutureProvider<List<Manga>>((ref) async {
  final sources = ref.watch(sourcesProvider);
  final settings = ref.watch(settingsProvider);
  if (!settings.customSourcesEnabled) return [];
  final enabledCustom = sources.where((s) => s.enabled && !s.isBuiltin).toList();

  final results = <Manga>[];
  for (final source in enabledCustom) {
    try {
      final fetcher = CustomSourceFetcher(
        name: source.title,
        feedUrl: source.feedUrl,
      );
      final mangas = await fetcher.fetch();
      results.addAll(mangas);
    } catch (_) {
      // Skip failed sources
    }
  }
  return results;
});

