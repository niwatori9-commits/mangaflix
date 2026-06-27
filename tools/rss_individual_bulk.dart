import "package:http/http.dart" as http;

/// エピソードページのHTMLから series_id を抽出
String? extractSeriesId(String html) {
  // HTMLエスケープ版
  final match = RegExp(r"series_id&quot;:&quot;([^&]+)&quot;").firstMatch(html);
  if (match != null) return match.group(1);
  // 通常JSON版
  final jsonMatch = RegExp(r'"series_id":"([^"]+)"').firstMatch(html);
  return jsonMatch?.group(1);
}

/// 個別RSSを取得して作品情報を返す
Future<Map<String, String?>> fetchWorkInfo(String origin, String seriesId) async {
  final client = http.Client();
  try {
    final rssUrl = "$origin/rss/series/$seriesId";
    final response = await client.get(
      Uri.parse(rssUrl),
      headers: {"User-Agent": "MangaKuru/1.0"},
    ).timeout(const Duration(seconds: 5));

    if (response.statusCode != 200) return {"title": null, "thumbnail": null, "author": null};

    final body = response.body;
    final ct = RegExp(r"<title>([^<]+)</title>").firstMatch(body)?.group(1) ?? "";
    final wm = RegExp(r"（(.+?)）").firstMatch(ct);
    final workTitle = wm?.group(1) ?? ct;

    // 最初のitemのenclosureとauthor
    final enc = RegExp(r'<enclosure[^>]+url="([^"]+)"').firstMatch(body)?.group(1);
    final author = RegExp(r"<author>([^<]+)</author>").firstMatch(body)?.group(1);

    return {"title": workTitle, "thumbnail": enc, "author": author};
  } catch (_) {
    return {"title": null, "thumbnail": null, "author": null};
  } finally {
    client.close();
  }
}

void main() async {
  // 統合RSSから各出版社の作品をスキャンする実証
  // 統合RSS → 各itemのlink → series_id抽出 → 個別RSSから作品名
  // のフローが正常に動作するかの確認

  final client = http.Client();

  final testRssSources = {
    "少年ジャンプ+": {"url": "https://shonenjumpplus.com/rss", "origin": "https://shonenjumpplus.com"},
    "サンデーうぇぶり": {"url": "https://www.sunday-webry.com/rss", "origin": "https://www.sunday-webry.com"},
    "コミックDAYS": {"url": "https://comic-days.com/rss", "origin": "https://comic-days.com"},
    "くらげバンチ": {"url": "https://kuragebunch.com/rss", "origin": "https://kuragebunch.com"},
  };

  for (final entry in testRssSources.entries) {
    print("=== " + entry.key + " ===");
    final data = entry.value;
    final rssUrl = data["url"]!;
    final origin = data["origin"]!;

    final rssResponse = await client.get(
      Uri.parse(rssUrl),
      headers: {"User-Agent": "MangaKuru/1.0"},
    );
    if (rssResponse.statusCode != 200) { print("RSS error\n"); continue; }

    // 統合RSSからitem.linkを取得
    final links = RegExp(r"<link>([^<]+)</link>").allMatches(rssResponse.body);
    final episodeUrls = links.map((m) => m.group(1)!).where((u) => u.contains("/episode/")).toSet().toList();
    print("episode URLs: " + episodeUrls.length.toString());

    // 各エピソードページからseries_idを抽出（重複排除しながら先頭5件のみ）
    final seenIds = <String>{};
    int fetched = 0;
    for (final epUrl in episodeUrls) {
      if (fetched >= 3) break; // 確認用に3件
      try {
        final pageRes = await client.get(
          Uri.parse(epUrl),
          headers: {"User-Agent": "Mozilla/5.0"},
        ).timeout(const Duration(seconds: 5));

        final seriesId = extractSeriesId(pageRes.body);
        if (seriesId != null && !seenIds.contains(seriesId)) {
          seenIds.add(seriesId);
          fetched++;

          // 個別RSSから作品情報取得
          final info = await fetchWorkInfo(origin, seriesId);
          print("  [" + fetched.toString() + "] series=$seriesId -> " + (info["title"] ?? "?"));
          if (info["thumbnail"] != null) print("      thumbnail: OK");
          if (info["author"] != null) print("      author: " + (info["author"] ?? ""));
        }
      } catch (_) {}
    }

    print("unique works: " + seenIds.length.toString());
    print("");
  }

  client.close();
}
