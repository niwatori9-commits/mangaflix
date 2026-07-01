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

/// Fetches manga items from a generic RSS/Atom feed for custom sources.
/// Uses each item's own title (not the channel title), which is appropriate
/// for non-publisher feeds where every item represents a distinct work.
class CustomSourceFetcher implements UpdateSource {
  @override
  final SourceType type;
  @override
  final String name;
  final String feedUrl;
  final http.Client _client;

  CustomSourceFetcher({
    required this.name,
    required this.feedUrl,
    this.type = SourceType.rss,
    http.Client? client,
  }) : _client = client ?? http.Client();

  @override
  Future<List<Manga>> fetch() async {
    try {
      final response = await _client
          .get(Uri.parse(WebUtils.applyProxy(feedUrl)), headers: {"User-Agent": "MangaKuru/1.0"})
          .timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) return [];

      final document = XmlDocument.parse(response.body);
      final root = document.rootElement;

      if (root.name.local == "feed") {
        return _parseAtom(document);
      }
      return _parseRss(document);
    } catch (_) {
      return [];
    }
  }

  List<Manga> _parseRss(XmlDocument document) {
    final channelTitle = document
        .findAllElements("channel")
        .firstOrNull
        ?.findElements("title")
        .firstOrNull
        ?.innerText
        .trim() ?? "";
    final workTitle = extractWorkTitleFromChannel(channelTitle);
    final items = document.findAllElements("item");
    return items.take(10).map((item) {
      final episodeTitle = _safeText(item, "title");
      final link = _safeText(item, "link");
      final pubDateStr = _safeText(item, "pubDate");
      final description = _safeText(item, "description");
      final author = _safeText(item, "author");

      String? enclosureUrl;
      final enclosure = item.findElements("enclosure").firstOrNull;
      if (enclosure != null) {
        enclosureUrl = enclosure.getAttribute("url");
      }
      if (enclosureUrl == null) {
        // Try <media:thumbnail> for platforms like Young Animal / comici
        final mediaThumb = item
            .findElements("media:thumbnail")
            .firstOrNull;
        if (mediaThumb != null) {
          enclosureUrl = mediaThumb.getAttribute("url");
        }
      }
      if (enclosureUrl == null) {
        // Try hentai-foundry style
        final thumb = item
            .findElements("thumbnail")
            .firstOrNull;
        if (thumb != null) {
          enclosureUrl = thumb.getAttribute("url");
        }
      }

      final useWorkTitle = workTitle != null && workTitle.isNotEmpty;
      final fallbackTitle = name.isNotEmpty ? name : episodeTitle;
      return Manga(
        id: link.isNotEmpty ? link : episodeTitle,
        title: useWorkTitle ? workTitle! : fallbackTitle,
        episodeTitle: useWorkTitle ? episodeTitle : null,
        author: author.isNotEmpty ? author : name,
        publisher: Publisher.custom,
        url: link.isNotEmpty ? link : null,
        imageUrl: enclosureUrl ?? _extractImageUrl(description),
        latestUpdate: _parseDate(pubDateStr),
        updateStatus: UpdateStatus.updated,
      );
    }).toList();
  }

  List<Manga> _parseAtom(XmlDocument document) {
    final entries = document.findAllElements("entry");
    return entries.map((entry) {
      final title = _safeText(entry, "title");
      final link = entry
              .findElements("link")
              .firstOrNull
              ?.getAttribute("href") ??
          "";
      final updated = _safeText(entry, "updated");
      final published = _safeText(entry, "published");
      final summary = _safeText(entry, "summary");
      final authorName = entry
              .findElements("author")
              .firstOrNull
              ?.findElements("name")
              .firstOrNull
              ?.innerText
              .trim() ??
          "";

      return Manga(
        id: link.isNotEmpty ? link : title,
        title: title,
        author: authorName.isNotEmpty ? authorName : name,
        publisher: Publisher.custom,
        url: link.isNotEmpty ? link : null,
        imageUrl: _extractImageUrl(summary),
        latestUpdate: _parseDate(updated.isNotEmpty ? updated : published),
        updateStatus: UpdateStatus.updated,
      );
    }).toList();
  }

  String _safeText(XmlElement parent, String tag, [String fallback = ""]) {
    return parent.findElements(tag).firstOrNull?.innerText.trim() ?? fallback;
  }

  DateTime? _parseDate(String dateStr) {
    if (dateStr.isEmpty) return null;
    return parseRssDate(dateStr);
  }

  String? _extractImageUrl(String? html) {
    if (html == null || html.isEmpty) return null;
    final match = RegExp(r'<img[^>]+src="([^"]+)"')
        .firstMatch(html);
    return match?.group(1);
  }
}


