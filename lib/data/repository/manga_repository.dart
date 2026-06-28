import "package:manga_kuru/data/source/comic_days_pickup_source.dart";
import "package:manga_kuru/data/source/comic_walker_source.dart";
import "package:manga_kuru/data/source/local_source.dart";
import "package:manga_kuru/data/source/magapoke_ranking_source.dart";
import "package:manga_kuru/data/source/ogp_fetcher.dart";
import "package:manga_kuru/data/source/work_rss_source.dart";
import "package:manga_kuru/data/source/update_source.dart";
import "package:manga_kuru/model/manga.dart";
import "package:manga_kuru/model/publisher.dart";
import "package:manga_kuru/model/update_status.dart";

class MangaRepository {
  final LocalSource _localSource;
  final List<UpdateSource> _sources;
  final OgpFetcher _ogpFetcher;

  MangaRepository({
    LocalSource? localSource,
    List<UpdateSource>? sources,
    OgpFetcher? ogpFetcher,
  }) : _localSource = localSource ?? LocalSource(),
       _sources = sources ?? _defaultSources(),
       _ogpFetcher = ogpFetcher ?? OgpFetcher();

  static List<UpdateSource> _defaultSources() {
    return [
      // Magapoke: ranked RSS (CDN)
      MagapokeRankingSource(),
      // Jump+: series RSS
      WorkRssSource(
        name: 'Jump+',
        feedUrl: 'https://shonenjumpplus.com/rss',
        publisher: Publisher.shonenJumpPlus,
        rssOrigin: 'https://shonenjumpplus.com',
      ),
      // Sunday Webry: series RSS
      WorkRssSource(
        name: 'Sunday Webry',
        feedUrl: 'https://www.sunday-webry.com/rss',
        publisher: Publisher.sundayWebry,
        rssOrigin: 'https://www.sunday-webry.com',
      ),
      // Comic DAYS: pickup RSS
      ComicDaysPickupSource(),
      // Kurage Bunch: series RSS
      WorkRssSource(
        name: 'Kurage Bunch',
        feedUrl: 'https://kuragebunch.com/rss',
        publisher: Publisher.kurageBunch,
        rssOrigin: 'https://kuragebunch.com',
      ),
      // Comic Walker: __NEXT_DATA__
      ComicWalkerSource(),
    ];
  }

  Future<Manga> enrichWithOgp(Manga manga) async {
    if (manga.url == null) return manga;
    final ogp = await _ogpFetcher.fetch(manga.url!);
    if (ogp.title == null && ogp.imageUrl == null) return manga;
    final needsTitleFallback = !_isValidWorkTitle(manga.title);
    final needsImageFallback =
        manga.ogImageUrl == null && manga.imageUrl == null;
    return manga.copyWith(
      title: needsTitleFallback && ogp.title != null ? ogp.title! : manga.title,
      ogImageUrl: needsImageFallback ? ogp.imageUrl : manga.ogImageUrl,
      normalizedTitle: needsTitleFallback && ogp.title != null
          ? ogp.title!
          : manga.normalizedTitle,
    );
  }

  bool _isValidWorkTitle(String title) {
    if (title.isEmpty) return false;
    for (final p in Publisher.values) {
      if (title == p.displayName) return false;
    }
    return true;
  }

  Future<List<Manga>> fetchAllUpdates() async {
    final results = <Manga>[];
    for (final source in _sources) {
      try {
        final mangas = await source.fetch();
        results.addAll(mangas.take(30));
      } catch (_) {}
    }
    return results;
  }

  Future<Map<Publisher, List<Manga>>> fetchUpdatesByPublisher() async {
    final all = await fetchAllUpdates();
    final map = <Publisher, List<Manga>>{};
    for (final manga in all) {
      map.putIfAbsent(manga.publisher, () => []).add(manga);
    }
    return map;
  }

  Future<List<Manga>> checkFavoriteUpdates() async {
    final favorites = await _localSource.loadFavorites();
    if (favorites.isEmpty) return [];
    final allUpdates = await fetchAllUpdates();
    return favorites.map((favorite) {
      final match = allUpdates.cast<Manga?>().firstWhere(
        (m) => m!.id == favorite.id,
        orElse: () => null,
      );
      if (match != null) {
        return favorite.copyWith(
          latestUpdate: match.latestUpdate,
          updateStatus: UpdateStatus.updated,
        );
      }
      return favorite.copyWith(updateStatus: UpdateStatus.noUpdate);
    }).toList();
  }

  Future<List<Manga>> getFavorites() => _localSource.loadFavorites();
  Future<void> addFavorite(Manga manga) async {
    final enriched = await enrichWithOgp(manga);
    await _localSource.addFavorite(enriched);
  }

  Future<void> removeFavorite(String mangaId) =>
      _localSource.removeFavorite(mangaId);
  Future<bool> isFavorite(String mangaId) => _localSource.isFavorite(mangaId);
}
