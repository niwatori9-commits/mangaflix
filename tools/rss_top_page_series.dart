import "package:http/http.dart" as http;

// series_id抽出（JSON内のHTMLエスケープ対応）
String? extractSeriesId(String html) {
  final match = RegExp(r"series_id&quot;:&quot;([^&]+)&quot;").firstMatch(html);
  if (match != null) return match.group(1);
  final jsonMatch = RegExp(r'"series_id":"([^"]+)"').firstMatch(html);
  return jsonMatch?.group(1);
}

void main() async {
  final client = http.Client();

  // 各出版社のトップページから作品一覧を取得→series_idを抽出
  final topPages = {
    "少年ジャンプ+": "https://shonenjumpplus.com/",
    "サンデーうぇぶり": "https://www.sunday-webry.com/",
    "コミックDAYS": "https://comic-days.com/",
    "くらげバンチ": "https://kuragebunch.com/",
  };

  for (final entry in topPages.entries) {
    print("=== " + entry.key + " トップページ ===");
    try {
      final response = await client.get(
        Uri.parse(entry.value),
        headers: {"User-Agent": "Mozilla/5.0"},
      ).timeout(const Duration(seconds: 10));

      // トップページにseries_idが含まれているか
      final seriesIds = RegExp(r"series_id&quot;:&quot;([^&]+)&quot;").allMatches(response.body);
      final uniqueIds = seriesIds.map((m) => m.group(1)!).toSet().toList();
      print("series_id count: " + uniqueIds.length.toString());
      if (uniqueIds.isNotEmpty) {
        print("  first 5: " + uniqueIds.take(5).join(", "));

        // 最初の作品の個別RSSを確認
        final rssUrl = "https:/" + entry.key.replaceAll(" ", "") + "/rss/series/" + uniqueIds[0];
        // 実際のURLは出版社によって異なるのでsite baseを構築
        final uri = Uri.parse(entry.value);
        final firstRss = uri.origin + "/rss/series/" + uniqueIds[0];
        try {
          final rssRes = await client.get(Uri.parse(firstRss), headers: {"User-Agent": "MangaKuru/1.0"});
          if (rssRes.statusCode == 200) {
            final ct = RegExp(r"<title>([^<]+)</title>").firstMatch(rssRes.body)?.group(1) ?? "?";
            final wm = RegExp(r"（(.+?)）").firstMatch(ct);
            print("  1st RSS: " + (wm?.group(1) ?? ct));
          } else {
            print("  1st RSS: HTTP " + rssRes.statusCode.toString());
          }
        } catch (e) {
          print("  1st RSS: ERROR " + e.toString());
        }
      }
    } catch (e) {
      print("ERROR: " + e.toString());
    }
    print("");
  }

  client.close();
}
