import "package:http/http.dart" as http;
import "package:html/parser.dart" as parser;
import "package:manga_kuru/core/rss_title_extractor.dart";
import "package:manga_kuru/data/source/update_source.dart";
import "package:manga_kuru/model/manga.dart";
import "package:manga_kuru/model/publisher.dart";
import "package:manga_kuru/model/source_type.dart";
import "package:manga_kuru/model/update_status.dart";
import "package:xml/xml.dart";

/// マガポケ専用Source
///
/// フロー:
///   1. ランキングページから作品一覧を取得
///   2. 各作品のトップページからRSSのCDN URLを取得
///   3. CDNのRSSからエピソード一覧を取得
///
/// RSS URL: https://mgpk-cdn.magazinepocket.com/static/rss/{id}/feed.xml
/// channel.title: "マガポケ（作品名）" → （ ）内から作品名抽出
class MagapokeRankingSource implements UpdateSource {
  @override
  SourceType get type => SourceType.rss;
  @override
  String get name => "マガポケ";
  final http.Client _client;

  MagapokeRankingSource({http.Client? client}) : _client = client ?? http.Client();

  @override
  Future<List<Manga>> fetch() async {
    // Step 1: ランキングから作品ID一覧を取得
    final workIds = await _fetchRankingWorkIds();
    if (workIds.isEmpty) return [];

    // Step 2: 各作品のRSSから最新エピソードを取得
    final mangas = <Manga>[];
    for (final id in workIds) {
      final manga = await _fetchWorkRss(id);
      if (manga != null) mangas.add(manga);
    }
    return mangas;
  }

  /// ランキングページから作品ID一覧を取得
  Future<List<String>> _fetchRankingWorkIds() async {
    try {
      final response = await _client
          .get(
            Uri.parse("https://pocket.shonenmagazine.com/ranking"),
            headers: {"User-Agent": "MangaKuru/1.0"},
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) return [];

      final doc = parser.parse(response.body);
      final h3s = doc.querySelectorAll("h3");
      final ids = <String>[];

      for (final h3 in h3s) {
        final title = h3.text.trim();
        if (title.length < 3) continue;

        String? workId;
        var parent = h3.parent;
        while (parent != null) {
          final link = parent.querySelector("a[href]");
          if (link != null) {
            final href = link.attributes["href"] ?? "";
            final idMatch = RegExp(r"/title/([0-9]+)").firstMatch(href);
            if (idMatch != null) {
              workId = idMatch.group(1)!;
              break;
            }
          }
          parent = parent.parent;
        }

        if (workId != null) ids.add(workId);
      }

      return ids;
    } catch (_) {
      return [];
    }
  }

  /// 作品個別RSSから最新エピソードを取得
  Future<Manga?> _fetchWorkRss(String titleId) async {
    try {
      // titleId "02038" -> RSS用ID "2038"
      final rssId = int.parse(titleId).toString();
      final rssUrl = "https://mgpk-cdn.magazinepocket.com/static/rss/$rssId/feed.xml";

      final response = await _client
          .get(Uri.parse(rssUrl), headers: {"User-Agent": "MangaKuru/1.0"})
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) return null;

      final doc = XmlDocument.parse(response.body);
      final channelTitle = doc
              .findAllElements("channel")
              .firstOrNull
              ?.findElements("title")
              .firstOrNull
              ?.innerText
              .trim() ??
          "";

      // channel.title から作品名を抽出
      final workTitle =
          extractWorkTitleFromChannel(channelTitle) ?? channelTitle;
      if (workTitle.isEmpty || workTitle == "マガポケ") return null;

      // 最初のitem（最新エピソード）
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
        id: link,
        title: workTitle,
        episodeTitle: episodeTitle,
        author: author,
        publisher: Publisher.magaPoke,
        url: link,
        imageUrl: enclosureUrl,
        latestUpdate: DateTime.tryParse(pubDateStr),
        updateStatus: UpdateStatus.updated,
      );
    } catch (_) {
      return null;
    }
  }
}
