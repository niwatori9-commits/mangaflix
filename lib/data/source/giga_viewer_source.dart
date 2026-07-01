import "package:http/http.dart" as http;
import "package:manga_kuru/core/rss_date_parser.dart";
import "package:manga_kuru/core/rss_title_extractor.dart";
import "package:manga_kuru/core/web_utils.dart";
import "package:manga_kuru/data/source/update_source.dart";
import "package:manga_kuru/model/manga.dart";
import "package:manga_kuru/model/publisher.dart";
import "package:manga_kuru/model/source_type.dart";
import "package:manga_kuru/model/update_status.dart";
import "package:xml/xml.dart";

/// GigaViewer 汎用RSSフィードから全出版社の更新を一括取得するSource。
///
/// 各出版社の /rss を1リクエストで取得し、itemタグを直接パース。
/// item.description からシリーズ名、enclosure からサムネイルを抽出するため、
/// 個別のエピソードページやシリーズRSSの追加取得は行わない。
class GigaViewerSource implements UpdateSource {
  /// Debug: stores the last fetch result for each site.
  static final Map<String, String> debugResults = {};
  /// Write debug info to a timestamped log file.
  static void _log(String message) {
    // Use print for debug mode; also write to a file for release
    print(message);
  }

  @override
  SourceType get type => SourceType.rss;
  @override
  String get name => "GigaViewer";

  final List<GigaViewerSiteConfig> _sites;
  final http.Client _client;

  GigaViewerSource({
    required List<GigaViewerSiteConfig> sites,
    http.Client? client,
  }) : _sites = sites,
       _client = client ?? http.Client();

  @override
  Future<List<Manga>> fetch() async {
    final all = <Manga>[];
    final enabled = _sites.where((s) => s.enabled).toList();
    for (int i = 0; i < enabled.length; i += 6) {
      final chunk = enabled.skip(i).take(4).toList();
      final results = await Future.wait(chunk.map((s) => _fetchSite(s)));
      for (final mangas in results) {
        all.addAll(mangas);
      }
    }
    return all;
  }

  Future<List<Manga>> _fetchSite(GigaViewerSiteConfig site) async {
    try {
      GigaViewerSource.debugResults[site.publisher.displayName] = "fetching...";
      _log("[GigaViewer] Fetching ${site.publisher.displayName}: ${site.feedUrl}");
      final url = WebUtils.applyProxy(site.feedUrl);
      final response = await _client
          .get(Uri.parse(url), headers: {"User-Agent": "MangaKuru/1.0"})
          .timeout(const Duration(seconds: 8));
      GigaViewerSource.debugResults[site.publisher.displayName] = "HTTP ${response.statusCode}, ${response.body.length} bytes";
      _log("[GigaViewer] ${site.publisher.displayName}: HTTP ${response.statusCode}, body ${response.body.length} bytes");
      if (response.statusCode != 200) {
        GigaViewerSource.debugResults[site.publisher.displayName] = "HTTP ${response.statusCode} SKIP";
        _log("[GigaViewer] ${site.publisher.displayName}: SKIP");
        return [];
      }

      final doc = XmlDocument.parse(response.body);
      final channelTitle = doc
          .findAllElements("channel")
          .firstOrNull
          ?.findElements("title")
          .firstOrNull
          ?.innerText
          .trim() ?? "";
      _log("[GigaViewer] ${site.publisher.displayName}: channel=[" + channelTitle + "]");
      final workTitleBase = extractWorkTitleFromChannel(channelTitle) ?? site.publisher.displayName;

      final items = doc.findAllElements("item").toList();
      GigaViewerSource.debugResults[site.publisher.displayName] = "OK: ${items.length} items";
      _log("[GigaViewer] ${site.publisher.displayName}: items=" + items.length.toString());
      return items.take(10).map((item) {
        final episodeTitle = _safeText(item, "title");
        final link = _safeText(item, "link");
        final pubDateStr = _safeText(item, "pubDate");
        final author = _safeText(item, "author");
        final description = _safeText(item, "description");

        // description がシリーズ名の場合がある（Jump+等）
        final useWorkTitle = workTitleBase != site.publisher.displayName ? workTitleBase : site.publisher.displayName;
        final seriesFromDesc = description.isNotEmpty && description != episodeTitle ? description : null;

        String? enclosureUrl;
        final enclosure = item.findElements("enclosure").firstOrNull;
        if (enclosure != null) enclosureUrl = enclosure.getAttribute("url");

        return Manga(
          id: link.isNotEmpty ? link : episodeTitle,
          title: seriesFromDesc ?? useWorkTitle,
          episodeTitle: episodeTitle,
          author: author.isNotEmpty ? author : "",
          publisher: site.publisher,
          url: link.isNotEmpty ? link : null,
          imageUrl: enclosureUrl,
          latestUpdate: parseRssDate(pubDateStr),
          updateStatus: UpdateStatus.updated,
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  String _safeText(XmlElement parent, String tag, [String fallback = ""]) {
    return parent.findElements(tag).firstOrNull?.innerText.trim() ?? fallback;
  }
}

class GigaViewerSiteConfig {
  final Publisher publisher;
  final String feedUrl;
  final bool enabled;

  const GigaViewerSiteConfig({
    required this.publisher,
    required this.feedUrl,
    this.enabled = true,
  });

  GigaViewerSiteConfig copyWith({bool? enabled}) =>
      GigaViewerSiteConfig(publisher: publisher, feedUrl: feedUrl, enabled: enabled ?? this.enabled);
}









