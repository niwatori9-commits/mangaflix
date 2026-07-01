import "package:http/http.dart" as http;
import "package:manga_kuru/core/rss_title_extractor.dart";
import "package:manga_kuru/core/work_title_guesser.dart";
import "package:manga_kuru/data/source/update_source.dart";
import "package:manga_kuru/model/manga.dart";
import "package:manga_kuru/model/publisher.dart";
import "package:manga_kuru/model/source_type.dart";
import "package:manga_kuru/model/update_status.dart";
import "package:xml/xml.dart";

class RssFetchException implements Exception {
  final String sourceName;
  final String message;
  RssFetchException(this.sourceName, this.message);
  @override
  String toString() => "[$sourceName] $message";
}

class RssSource implements UpdateSource {
  @override
  final SourceType type;
  @override
  final String name;
  final String feedUrl;
  final Publisher publisher;
  final http.Client _client;

  RssSource({
    required this.name,
    required this.feedUrl,
    required this.publisher,
    this.type = SourceType.rss,
    http.Client? client,
  }) : _client = client ?? http.Client();

  @override
  Future<List<Manga>> fetch() async {
    try {
      final response = await _client
          .get(Uri.parse(feedUrl), headers: {"User-Agent": "MangaKuru/1.0"})
          .timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        throw RssFetchException(name, "HTTP ${response.statusCode}");
      }

      final document = XmlDocument.parse(response.body);
      final root = document.rootElement;

      if (root.name.local == "feed") return _parseAtom(document);
      return _parseRss(document);
    } on RssFetchException {
      rethrow;
    } on Exception catch (e) {
      throw RssFetchException(name, "通信エラー: ${e.runtimeType}");
    }
  }

  List<Manga> _parseRss(XmlDocument document) {
    final channelTitle = document
            .findAllElements("channel")
            .firstOrNull
            ?.findElements("title")
            .firstOrNull
            ?.innerText
            .trim() ??
        "";

    // channel.title から作品名抽出（（）内）
    // 抽出できない場合はchannel.titleそのまま（出版社名）
    var workTitle = extractWorkTitleFromChannel(channelTitle) ?? channelTitle;

    // channel.title が出版社名の場合、item.titleからの推測を試みる
    final isPublisherName = Publisher.values.any((p) => p.displayName == workTitle);

    final items = document.findAllElements("item");
    return items.map((item) {
      final episodeTitleRaw = _safeText(item, "title", "無題");
      final link = _safeText(item, "link");
      final pubDateStr = _safeText(item, "pubDate");
      final description = _safeText(item, "description");

      // 作品名推測（item.titleから）: 出版社名表示を避けるための補助
      String effectiveTitle = workTitle;
      if (isPublisherName) {
        final guessed = guessWorkTitleFromItem(episodeTitleRaw);
        if (guessed != null) effectiveTitle = guessed;
      }

      String? enclosureUrl;
      final enclosure = item.findElements("enclosure").firstOrNull;
      if (enclosure != null) {
        enclosureUrl = enclosure.getAttribute("url");
      }
      if (enclosureUrl == null) {
        final mediaThumb = item.findElements("thumbnail").firstOrNull;
        if (mediaThumb != null) enclosureUrl = mediaThumb.getAttribute("url");
      }

      return Manga(
        id: link,
        title: effectiveTitle,
        episodeTitle: episodeTitleRaw,
        author: _safeText(item, "author"),
        publisher: publisher,
        url: link,
        imageUrl: enclosureUrl ?? _extractImageUrl(description.isNotEmpty ? description : null),
        latestUpdate: _parseDate(pubDateStr.isNotEmpty ? pubDateStr : null),
        updateStatus: UpdateStatus.updated,
      );
    }).toList();
  }

  List<Manga> _parseAtom(XmlDocument document) {
    final feedTitle =
        document.findAllElements("feed").firstOrNull?.findElements("title").firstOrNull?.innerText.trim() ?? "";
    var workTitle = extractWorkTitleFromChannel(feedTitle) ?? feedTitle;
    final isPublisherName = Publisher.values.any((p) => p.displayName == workTitle);

    final entries = document.findAllElements("entry");
    return entries.map((entry) {
      final titleRaw = _safeText(entry, "title", "無題");
      final link = entry.findElements("link").firstOrNull?.getAttribute("href") ?? "";
      final updated = _safeText(entry, "updated");
      final published = _safeText(entry, "published");
      final summary = _safeText(entry, "summary");
      final authorName = entry.findElements("author").firstOrNull?.findElements("name").firstOrNull?.innerText.trim() ?? "";

      String effectiveTitle = workTitle;
      if (isPublisherName) {
        final guessed = guessWorkTitleFromItem(titleRaw);
        if (guessed != null) effectiveTitle = guessed;
      }

      return Manga(
        id: link,
        title: effectiveTitle,
        episodeTitle: titleRaw,
        author: authorName,
        publisher: publisher,
        url: link,
        imageUrl: _extractImageUrl(summary.isNotEmpty ? summary : null),
        latestUpdate: _parseDate(updated.isNotEmpty ? updated : (published.isNotEmpty ? published : null)),
        updateStatus: UpdateStatus.updated,
      );
    }).toList();
  }

  String _safeText(XmlElement parent, String tag, [String fallback = ""]) {
    return parent.findElements(tag).firstOrNull?.innerText.trim() ?? fallback;
  }

  DateTime? _parseDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return null;
    return parseRssDate(dateStr);
  }

  String? _extractImageUrl(String? html) {
    if (html == null || html.isEmpty) return null;
    final match = RegExp(r"<img[^>]+src=""([^""]+)""").firstMatch(html);
    return match?.group(1);
  }
}

