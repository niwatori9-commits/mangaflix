import "package:http/http.dart" as http;
import "package:html/parser.dart" as parser;
import "package:manga_kuru/core/rss_title_extractor.dart";
import "package:manga_kuru/data/source/update_source.dart";
import "package:manga_kuru/model/manga.dart";
import "package:manga_kuru/model/publisher.dart";
import "package:manga_kuru/model/source_type.dart";
import "package:manga_kuru/model/update_status.dart";
import "package:xml/xml.dart";

/// R~bNDAYSpSource
///
/// t[:
///   1. sbNAbv/LOy[Wiꗗ擾
///   2. eǐRSS擾
///   3. RSS URL: https://comic-days.com/rss/series/{seriesId}
class ComicDaysPickupSource implements UpdateSource {
  @override
  SourceType get type => SourceType.rss;
  @override
  String get name => "R~bNDAYS";
  final http.Client _client;

  ComicDaysPickupSource({http.Client? client}) : _client = client ?? http.Client();

  @override
  Future<List<Manga>> fetch() async {
    final mangas = <Manga>[];

    // sbNAbvy[WiID擾
    final pickupIds = await _fetchPickupSeriesIds();
    mangas.addAll(await _fetchAllWorkRss(pickupIds));

    // LOy[W擾i20ixj
    final rankingIds = await _fetchRankingSeriesIds();
    mangas.addAll(await _fetchAllWorkRss(rankingIds));

    // d
    final seen = <String>{};
    return mangas.where((m) {
      if (seen.contains(m.id)) return false;
      seen.add(m.id);
      return true;
    }).toList();
  }

  Future<List<String>> _fetchPickupSeriesIds() async {
    try {
      final response = await _client
          .get(
            Uri.parse("https://comic-days.com/pickup"),
            headers: {"User-Agent": "MangaKuru/1.0"},
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) return [];

      return _extractSeriesIdsFromHtml(response.body);
    } catch (_) {
      return [];
    }
  }

  Future<List<String>> _fetchRankingSeriesIds() async {
    try {
      final response = await _client
          .get(
            Uri.parse("https://comic-days.com/ranking"),
            headers: {"User-Agent": "MangaKuru/1.0"},
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) return [];

      return _extractSeriesIdsFromHtml(response.body);
    } catch (_) {
      return [];
    }
  }

  List<String> _extractSeriesIdsFromHtml(String html) {
    final ids = <String>{};

    // HTMLGXP[v data-gtm-data-layer
    for (final m in RegExp(r'series_id&quot;:&quot;(\d+)&quot;').allMatches(html)) {
      ids.add(m.group(1)!);
    }

    // JSON
    for (final m in RegExp(r'"series_id":"(\d+)"').allMatches(html)) {
      ids.add(m.group(1)!);
    }

    // URLp^[ /episode/{seriesId}_{episodeId} ܂ /series/{seriesId}
    for (final m in RegExp(r'/(?:episode|series)/(\d+)').allMatches(html)) {
      ids.add(m.group(1)!);
    }

    return ids.take(30).toList();
  }

  Future<List<Manga>> _fetchAllWorkRss(List<String> seriesIds) async {
    final mangas = <Manga>[];
    for (final seriesId in seriesIds) {
      final manga = await _fetchWorkRss(seriesId);
      if (manga != null) mangas.add(manga);
      if (mangas.length >= 10) break;
    }
    return mangas;
  }

  Future<Manga?> _fetchWorkRss(String seriesId) async {
    try {
      final rssUrl = "https://comic-days.com/rss/series/$seriesId";

      final response = await _client
          .get(Uri.parse(rssUrl), headers: {"User-Agent": "MangaKuru/1.0"})
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) return null;
      if (response.body.isEmpty) return null;
      if (!response.body.contains("channel") && !response.body.contains("<rss")) return null;

      final doc = XmlDocument.parse(response.body);
      final channel = doc.findAllElements("channel").firstOrNull;
      if (channel == null) return null;

      final channelTitle =
          channel.findElements("title").firstOrNull?.innerText.trim() ?? "";
      final workTitle =
          extractWorkTitleFromChannel(channelTitle) ?? channelTitle;
      if (workTitle.isEmpty || workTitle == Publisher.comicDays.displayName) return null;

      final items = doc.findAllElements("item").toList();
      if (items.isEmpty) return null;

      final firstItem = items.first;
      final episodeTitle =
          firstItem.findElements("title").firstOrNull?.innerText.trim() ?? "";
      final link =
          firstItem.findElements("link").firstOrNull?.innerText.trim() ?? "";
      final pubDateStr =
          firstItem.findElements("pubDate").firstOrNull?.innerText.trim() ?? "";
      final author =
          firstItem.findElements("author").firstOrNull?.innerText.trim() ?? "";

      String? enclosureUrl;
      final enclosure = firstItem.findElements("enclosure").firstOrNull;
      if (enclosure != null) {
        enclosureUrl = enclosure.getAttribute("url");
      }

      return Manga(
        id: seriesId,
        title: workTitle,
        episodeTitle: episodeTitle,
        author: author,
        publisher: Publisher.comicDays,
        url: link.isNotEmpty ? link : "https://comic-days.com/episode/",
        imageUrl: enclosureUrl,
        latestUpdate: DateTime.tryParse(pubDateStr),
        updateStatus: UpdateStatus.updated,
      );
    } catch (_) {
      return null;
    }
  }
}
