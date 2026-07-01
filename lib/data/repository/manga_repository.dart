import "package:manga_kuru/data/source/local_source.dart";
import "package:manga_kuru/data/source/magapoke_ranking_source.dart";
import "package:manga_kuru/data/source/giga_viewer_source.dart";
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
      MagapokeRssSource(),
      GigaViewerSource(sites: [
        GigaViewerSiteConfig(publisher: Publisher.shonenJumpPlus, feedUrl: "https://shonenjumpplus.com/rss"),
        GigaViewerSiteConfig(publisher: Publisher.tonariNoYj, feedUrl: "https://tonarinoyj.jp/rss"),
        GigaViewerSiteConfig(publisher: Publisher.comicDays, feedUrl: "https://comic-days.com/rss"),
        GigaViewerSiteConfig(publisher: Publisher.andSofa, feedUrl: "https://andsofa.com/rss"),
        GigaViewerSiteConfig(publisher: Publisher.morningTwo, feedUrl: "https://morning-two.com/rss"),
        GigaViewerSiteConfig(publisher: Publisher.tsukiMagaKichi, feedUrl: "https://comic.manga-magazine.com/rss"),
        GigaViewerSiteConfig(publisher: Publisher.bibliosirius, feedUrl: "https://bibliosirius.kodansha.co.jp/rss"),
        GigaViewerSiteConfig(publisher: Publisher.kuragebunch, feedUrl: "https://kuragebunch.com/rss"),
        GigaViewerSiteConfig(publisher: Publisher.comicBunchKai, feedUrl: "https://comicbunch-kai.com/rss"),
        GigaViewerSiteConfig(publisher: Publisher.kujirabunch, feedUrl: "https://kujirabunch.com/rss"),
        GigaViewerSiteConfig(publisher: Publisher.herosWeb, feedUrl: "https://heros-web.com/rss"),
        GigaViewerSiteConfig(publisher: Publisher.comicBorder, feedUrl: "https://comicborder.com/rss"),
        GigaViewerSiteConfig(publisher: Publisher.comicGardo, feedUrl: "https://comic-gardo.com/rss"),
        GigaViewerSiteConfig(publisher: Publisher.comicGardoPlus, feedUrl: "https://comic-gardo-plus.com/rss"),
        GigaViewerSiteConfig(publisher: Publisher.comicZenon, feedUrl: "https://comic-zenon.com/rss"),
        GigaViewerSiteConfig(publisher: Publisher.magcomi, feedUrl: "https://magcomi.com/rss"),
        GigaViewerSiteConfig(publisher: Publisher.webAction, feedUrl: "https://comic-action.com/rss"),
        GigaViewerSiteConfig(publisher: Publisher.comicTrail, feedUrl: "https://comic-trail.com/rss"),
        GigaViewerSiteConfig(publisher: Publisher.mangaTimeSquare, feedUrl: "https://manga-time-square.com/rss"),
        GigaViewerSiteConfig(publisher: Publisher.feelWeb, feedUrl: "https://feelweb.jp/rss"),
        GigaViewerSiteConfig(publisher: Publisher.sundayWebry, feedUrl: "https://www.sunday-webry.com/rss"),
        GigaViewerSiteConfig(publisher: Publisher.ogyaaa, feedUrl: "https://ogyaaa.com/rss"),
        GigaViewerSiteConfig(publisher: Publisher.comicEarthstar, feedUrl: "https://comic-earthstar.com/rss"),
        GigaViewerSiteConfig(publisher: Publisher.ourFeel, feedUrl: "https://ourfeel.jp/rss"),
        GigaViewerSiteConfig(publisher: Publisher.comicSeasons, feedUrl: "https://comic-seasons.com/rss"),
        GigaViewerSiteConfig(publisher: Publisher.ichicomi, feedUrl: "https://ichicomi.com/rss"),
        GigaViewerSiteConfig(publisher: Publisher.comicYours, feedUrl: "https://comic-yours.com/rss"),
      ]),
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
        results.addAll(mangas);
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
    // Ensure all publishers are in the map (even empty ones) to show section headers
    for (final p in Publisher.values) {
      map.putIfAbsent(p, () => []);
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








