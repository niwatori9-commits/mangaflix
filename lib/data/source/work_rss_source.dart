import "package:http/http.dart" as http;
import "package:manga_kuru/core/rss_title_extractor.dart";
import "package:manga_kuru/core/rss_date_parser.dart";
import "package:manga_kuru/core/web_utils.dart";
import "package:manga_kuru/data/source/update_source.dart";
import "package:manga_kuru/model/manga.dart";
import "package:manga_kuru/model/publisher.dart";
import "package:manga_kuru/model/source_type.dart";
import "package:manga_kuru/model/update_status.dart";
import "package:xml/xml.dart";

/// RSS  RSS ϊSourceiyʔŁj
///
/// t[:
///   1. RSSitem.link10擾
///   2. eGs\[hy[WHTMLseries_id𒊏o
///   3. j[Nseries_idɑ΂ČRSSfetch
///   4. channel.titlei jim{enclosure.urlŃTlCm
///
/// Ή: Wv+, Tf[Ԃ, 炰o` Ȃ
class WorkRssSource implements UpdateSource {
  @override
  final SourceType type;
  @override
  final String name;
  final Publisher publisher;
  final String rssOrigin;
  final http.Client _client;
  final String feedUrl;

  final String workRssPath;
  final String workRssUrlSuffix;

  WorkRssSource({
    required this.name,
    required this.feedUrl,
    required this.publisher,
    required this.rssOrigin,
    this.type = SourceType.rss,
    this.workRssPath = '/rss/series/',
    this.workRssUrlSuffix = '',
    http.Client? client,
  }) : _client = client ?? http.Client();

  @override
  Future<List<Manga>> fetch() async {
    try {
      // Step 1: RSS擾
      final response = await _client
          .get(Uri.parse(WebUtils.applyProxy(feedUrl)), headers: {"User-Agent": "MangaKuru/1.0"})
          .timeout(const Duration(seconds: 20));

      if (response.statusCode != 200) {
        print("[WorkRss: $name] Main feed HTTP ${response.statusCode}: $feedUrl");
        return [];
      }
      final doc = XmlDocument.parse(response.body);
      print("[WorkRss: $name] Main feed OK: ${response.body.length} bytes, trying feed: $feedUrl");
      final items = doc.findAllElements("item").toList();
      print("[WorkRss: $name] Items from main feed: ${items.length}");
      if (items.isEmpty) {
        print("[WorkRss: $name] Main feed has no items: $feedUrl");
        return [];
      }

      // Step 2: 5̃Gs\[hURLseries_id𒊏o
      final episodeUrls = items
          .map((item) => item.findElements("link").firstOrNull?.innerText.trim() ?? "")
          .where((url) => url.isNotEmpty)
          .take(10)
          .toList();
      print("[WorkRss: $name] Episode URLs extracted: ${episodeUrls.length}");
      if (episodeUrls.isNotEmpty) print("[WorkRss: $name] First URL: {episodeUrls[0]}");

      final seen = <String>{};
      final mangas = <Manga>[];

      for (final url in episodeUrls) {
        if (mangas.length >= 5) break;
        final seriesId = await _fetchSeriesId(url);
        if (seriesId == null || seriesId.isEmpty) {
          print("[WorkRss: $name] No series ID found for: $url");
          continue;
        }
        print("[WorkRss: $name] series_id=$seriesId from $url");
        if (seen.contains(seriesId)) continue;
        seen.add(seriesId);

        final manga = await _fetchWorkRss(seriesId, url);
        if (manga != null) {
          print("[WorkRss: $name] Work RSS success: ${manga.title}");
          mangas.add(manga);
        } else {
          print("[WorkRss: $name] Work RSS returned null for series $seriesId");
        }
      }

      print("[WorkRss: $name] Returning ${mangas.length} mangas");
      return mangas;
    } catch (e) {
      print("[WorkRss: $name] fetch() error: $e");
      return [];
    }
  }

  /// Gs\[hy[WHTMLseries_id𒊏o
  Future<String?> _fetchSeriesId(String episodeUrl) async {
    try {
      final response = await _client
          .get(Uri.parse(WebUtils.applyProxy(episodeUrl)), headers: {"User-Agent": "MangaKuru/1.0"})
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) return null;

      final html = response.body;

      // data-gtm-data-layeriHTMLGXP[vŁj
      final m1 = RegExp(r'series_id&quot;:&quot;([^&]+)&quot;').firstMatch(html);
      if (m1 != null) return m1.group(1)!;

      // JSON
      final m2 = RegExp(r'"series_id":"([^"]+)"').firstMatch(html);
      if (m2 != null) return m2.group(1)!;

      // data-series-hash (Young Animal / comici platform)
      final m3 = RegExp(r'data-series-hash="([^"]+)"').firstMatch(html);
      if (m3 != null) return m3.group(1)!;

      return null;
    } catch (_) {
      return null;
    }
  }

  /// RSSi擾
  Future<Manga?> _fetchWorkRss(String seriesId, String episodeUrl) async {
    try {
      final rssUrl = "$rssOrigin$workRssPath$seriesId$workRssUrlSuffix";
      final response = await _client
          .get(Uri.parse(WebUtils.applyProxy(rssUrl)), headers: {"User-Agent": "MangaKuru/1.0"})
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) return null;

      final doc = XmlDocument.parse(response.body);
      final channel = doc.findAllElements("channel").firstOrNull;
      if (channel == null) return null;

      final channelTitle =
          channel.findElements("title").firstOrNull?.innerText.trim() ?? "";
      final workTitle =
          extractWorkTitleFromChannel(channelTitle) ?? channelTitle;
      if (workTitle.isEmpty || workTitle == publisher.displayName) return null;

      final items = doc.findAllElements("item").toList();
      if (items.isEmpty) return null;

      final first = items.first;
      final episodeTitle =
          first.findElements("title").firstOrNull?.innerText.trim() ?? "";
      final link =
          first.findElements("link").firstOrNull?.innerText.trim() ?? "";
      final pubDateStr =
          first.findElements("pubDate").firstOrNull?.innerText.trim() ?? "";
      final author =
          first.findElements("author").firstOrNull?.innerText.trim() ?? "";

      String? enclosureUrl;
      final enclosure = first.findElements("enclosure").firstOrNull;
      if (enclosure != null) {
        enclosureUrl = enclosure.getAttribute("url");
      }
      if (enclosureUrl == null) {
        final mediaThumb = first.findElements("thumbnail").firstOrNull;
        if (mediaThumb != null) enclosureUrl = mediaThumb.getAttribute("url");
      }

      return Manga(
        id: seriesId,
        title: workTitle,
        episodeTitle: episodeTitle,
        author: author,
        publisher: publisher,
        url: link.isNotEmpty ? link : episodeUrl,
        imageUrl: enclosureUrl,
        latestUpdate: parseRssDate(pubDateStr),
        updateStatus: UpdateStatus.updated,
      );
    } catch (_) {
      return null;
    }
  }
}



