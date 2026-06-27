import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:manga_kuru/data/source/local_source.dart';
import 'package:manga_kuru/data/source/ogp_fetcher.dart';
import 'package:manga_kuru/data/repository/manga_repository.dart';

final localSourceProvider = Provider<LocalSource>((ref) => LocalSource());
final ogpFetcherProvider = Provider<OgpFetcher>((ref) => OgpFetcher());

final mangaRepositoryProvider = Provider<MangaRepository>((ref) {
  return MangaRepository(
    localSource: ref.watch(localSourceProvider),
    ogpFetcher: ref.watch(ogpFetcherProvider),
  );
});
