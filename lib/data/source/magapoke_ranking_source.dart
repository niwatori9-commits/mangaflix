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
import "package:html/parser.dart" as parser;

/// Magapoke RSS-based source (pure RSS, no ranking scraping).
///
/// Architecture:
///   1. Work IDs are either built-in defaults or user-registered.
///   2. Each work ID → RSS feed URL.
///   3. Feed is fetched, parsed, and converted to Manga.
///   4. Concurrent fetching with controlled parallelism.
///
/// RSS URL: https://mgpk-cdn.magazinepocket.com/static/rss/{rssId}/feed.xml
/// Work IDs can be found from Magapoke series page URL:
///   https://pocket.shonenmagazine.com/title/{id}
class MagapokeRssSource implements UpdateSource {
  @override
  SourceType get type => SourceType.rss;
  @override
  String get name => "マガポケ";

  static const List<String> _defaultWorkIds = [];
  bool _initialized = false;
  final Set<String> _workIds = Set<String>.of(_defaultWorkIds);
  final http.Client _client;
  static const int _maxConcurrent = 4;

  MagapokeRssSource({List<String>? workIds, http.Client? client})
      : _client = client ?? http.Client() {
    if (workIds != null) _workIds.addAll(workIds);
  }

  void registerWorkId(String workId) => _workIds.add(workId);

  /// Discover work IDs from Magapoke homepage and ranking page
  Future<void> _ensureInitialized() async {
    if (_initialized) return;
    _initialized = true;
    await _discoverWorkIds();
  }

  Future<void> _discoverWorkIds() async {
    // Try multiple sources
    final urls = [
      "https://pocket.shonenmagazine.com/",
      "https://pocket.shonenmagazine.com/ranking",
      "https://pocket.shonenmagazine.com/sitemap.xml",
    ];
    
    for (final url in urls) {
      try {
        final response = await _client
            .get(Uri.parse(url), headers: {"User-Agent": "MangaKuru/1.0"})
            .timeout(const Duration(seconds: 15));
        if (response.statusCode != 200) {
          print("[Magapoke] DISCOVER $url: HTTP ${response.statusCode}");
          continue;
        }
        
        if (url.contains("sitemap.xml")) {
          // Sitemap: extract IDs from <loc> tags containing /title/
          final body = response.body;
          for (final m in RegExp(r"/title/([0-9]+)").allMatches(body)) {
            _workIds.add(m.group(1)!);
          }
        } else {
          // HTML page: parse and find links
          final doc = parser.parse(response.body);
          for (final a in doc.querySelectorAll("a[href]")) {
            final href = a.attributes["href"] ?? "";
            final match = RegExp(r"/title/([0-9]+)").firstMatch(href);
            if (match != null) {
              _workIds.add(match.group(1)!);
            }
          }
        }
        
        if (_workIds.isNotEmpty) {
          print("[Magapoke] DISCOVERED ${_workIds.length} work IDs from $url");
          return;
        }
      } catch (e) {
        print("[Magapoke] DISCOVER $url: error $e");
      }
    }
    
    // Fallback: known popular Magapoke work IDs
    if (_workIds.isEmpty) {
      print("[Magapoke] DISCOVERY FAILED: using fallback IDs");
      for (final id in _fallbackWorkIds) {
        _workIds.add(id);
      }
      if (_workIds.isNotEmpty) {
        print("[Magapoke] Using ${_workIds.length} fallback IDs");
      }
    }
  }

  static const List<String> _fallbackWorkIds = [
    "1768",  // ??????????
    "2038",
    "1887",
    "2893",
    "1822",
    "2002",
    "2076",
    "1923",
    "3053",
    "1648",
    "3339",
    "2584",
    "2752",
    "3191",
    "2282",
    "1839",
    "3497",
    "1682",
    "2615",
    "2887",
    "3018",
    "1732",
    "3123",
    "3440",
    "3651",
    "1855",
    "3291",
    "2965",
    "2117",
    "2485",
    "2684",
    "3180",
    "2529",
    "3412",
    "2836",
    "1636",
    "3659",
    "2638",
    "2916",
    "3101",
    "2879",
    "2381",
    "2042",
    "3349",
    "3221",
    "3504",
    "2818",
    "3623",
    "2709",
    "3314",
    "2465",
    "2304",
    "3538",
    "1959",
    "3275",
    "3119",
    "3571",
    "2331",
    "2021",
    "2259",
    "2017",
    "3067",
    "2925",
    "2393",
    "2513",
    "2972",
    "1698",
    "3628",
    "2299",
    "3669",
    "2268",
    "2630",
    "1986",
    "2075",
    "2181",
    "1936",
    "3693",
    "2390",
    "1663",
    "1726",
    "2144",
    "2013",
    "2023",
    "1743",
    "2940",
    "3557",
    "1982",
    "1896",
    "3501",
    "2597",
    "2062",
    "2860",
    "1629",
    "3475",
    "2295",
    "2798",
    "2662",
    "3595",
    "3076",
    "2907",
  ];

  @override
  Future<List<Manga>> fetch() async {
    await _ensureInitialized();
    if (_workIds.isEmpty) {
      print("[Magapoke] SKIP: no work IDs registered");
      return [];
    }

    final ids = _workIds.toList();
    print("[Magapoke] START: ${ids.length} work IDs, concurrency=$_maxConcurrent");
    for (final id in ids) {
      print("[Magapoke]   work ID in list: $id");
    }

    final allMangas = <Manga>[];
    for (int i = 0; i < ids.length; i += _maxConcurrent) {
      final chunk = ids.skip(i).take(_maxConcurrent).toList();
      print("[Magapoke] Chunk ${i ~/ _maxConcurrent + 1}: IDs=$chunk");
      final results = await Future.wait(chunk.map((id) => _fetchWorkRss(id)));
      final valid = results.whereType<Manga>().toList();
      print("[Magapoke] Chunk ${i ~/ _maxConcurrent + 1}: ${valid.length}/${chunk.length} valid");
      allMangas.addAll(valid);
    }

    print("[Magapoke] Before filter: ${allMangas.length} mangas");
    allMangas.sort((a, b) {
      final aTime = a.latestUpdate ?? DateTime(2000);
      final bTime = b.latestUpdate ?? DateTime(2000);
      return bTime.compareTo(aTime);
    });

    final cutoff = DateTime.now().subtract(const Duration(days: 7));
    final before = allMangas.length;
    allMangas.retainWhere((m) {
      final keep = m.latestUpdate != null && m.latestUpdate!.isAfter(cutoff);
      if (!keep) print("[Magapoke] FILTERED: ${m.title} (update=${m.latestUpdate})");
      return keep;
    });
    print("[Magapoke] After 7d filter: ${allMangas.length} (dropped ${before - allMangas.length})");
    print("[Magapoke] RETURN: ${allMangas.length} mangas");
    return allMangas;
  }

  Future<Manga?> _fetchWorkRss(String titleId) async {
    // --- Step 1: RSS URL generation ---
    final rssId = int.tryParse(titleId)?.toString();
    if (rssId == null) {
      print("[Magapoke] RSS SKIP: cannot parse work ID '$titleId'");
      return null;
    }
    final rssUrl = "https://mgpk-cdn.magazinepocket.com/static/rss/$rssId/feed.xml";
    print("[Magapoke] RSS URL: rawID=$titleId -> rssID=$rssId -> $rssUrl");

    try {
      // --- Step 2: HTTP fetch ---
      final resolvedUrl = WebUtils.applyProxy(rssUrl);
      print("[Magapoke] HTTP GET: $resolvedUrl");
      final response = await _client
          .get(Uri.parse(resolvedUrl),
              headers: {"User-Agent": "MangaKuru/1.0"})
          .timeout(const Duration(seconds: 12));

      print("[Magapoke] HTTP $titleId: status=${response.statusCode} bodyLen=${response.body.length}");
      if (response.statusCode != 200) {
        print("[Magapoke] RSS $titleId: HTTP ${response.statusCode}, body=${response.body.length > 200 ? response.body.substring(0, 200) : response.body}");
        return null;
      }

      // --- Step 3: RSS parse ---
      XmlDocument doc;
      try {
        doc = XmlDocument.parse(response.body);
      } catch (e) {
        print("[Magapoke] RSS $titleId: XML parse error: $e (body len=${response.body.length})");
        return null;
      }

      final channel = doc.findAllElements("channel").firstOrNull;
      final channelTitle = channel?.findElements("title").firstOrNull?.innerText.trim() ?? "";
      print("[Magapoke] RSS $titleId: channelTitle='$channelTitle'");

      final workTitle = extractWorkTitleFromChannel(channelTitle) ?? channelTitle;
      print("[Magapoke] RSS $titleId: workTitle='$workTitle'");

      if (workTitle.isEmpty) {
        print("[Magapoke] RSS $titleId: SKIP (empty workTitle)");
        return null;
      }
      if (workTitle == "マガポケ") {
        print("[Magapoke] RSS $titleId: SKIP (title is publisher name 'マガポケ')");
        return null;
      }

      final items = doc.findAllElements("item").toList();
      print("[Magapoke] RSS $titleId: ${items.length} items found");
      if (items.isEmpty) {
        print("[Magapoke] RSS $titleId: SKIP (no items)");
        return null;
      }

      // --- Step 4: Item parse (try first item only) ---
      final firstItem = items.first;

      final episodeTitle = safeText(firstItem, "title");
      final link = safeText(firstItem, "link");
      final author = safeText(firstItem, "author");
      final pubDateStr = safeText(firstItem, "pubDate");

      if (link.isEmpty) {
        print("[Magapoke] RSS $titleId: SKIP (empty link in first item)");
        // Try next item if available
        if (items.length >= 2) {
          final second = items[1];
          final slink = safeText(second, "link");
          if (slink.isNotEmpty) {
            print("[Magapoke] RSS $titleId: falling back to item 2");
            return _buildManga(titleId, workTitle, safeText(second, "title"),
                safeText(second, "link"), safeText(second, "pubDate"),
                safeText(second, "author"), extractImageUrl(second));
          }
        }
        return null;
      }

      final imageUrl = extractImageUrl(firstItem);
      print("[Magapoke] RSS $titleId: episode='$episodeTitle' image=$imageUrl");

      final pubDate = DateTime.tryParse(pubDateStr);
      print("[Magapoke] RSS $titleId: pubDate='$pubDateStr' -> $pubDate");

      return _buildManga(titleId, workTitle, episodeTitle, link, pubDateStr, author, imageUrl);

    } catch (e) {
      print("[Magapoke] RSS $titleId: UNEXPECTED error: $e");
      return null;
    }
  }

  Manga _buildManga(String titleId, String title, String episodeTitle,
      String link, String pubDateStr, String author, String? imageUrl) {
    return Manga(
      id: "mgpk_${titleId}_$link",
      title: title,
      episodeTitle: episodeTitle.isNotEmpty ? episodeTitle : null,
      author: author,
      publisher: Publisher.magaPoke,
      url: link.isNotEmpty ? link : null,
      imageUrl: imageUrl,
      latestUpdate: parseRssDate(pubDateStr),
      updateStatus: UpdateStatus.updated,
    );
  }

  String safeText(XmlElement parent, String tag) {
    return parent.findElements(tag).firstOrNull?.innerText.trim() ?? "";
  }

  String? extractImageUrl(XmlElement item) {
    final enclosure = item.findElements("enclosure").firstOrNull;
    if (enclosure != null) {
      final url = enclosure.getAttribute("url");
      if (url != null && url.isNotEmpty) return url;
    }
    final mediaThumb = item.findElements("thumbnail").firstOrNull;
    if (mediaThumb != null) {
      final url = mediaThumb.getAttribute("url");
      if (url != null && url.isNotEmpty) return url;
    }
    return null;
  }
}


