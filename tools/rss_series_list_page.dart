import "package:http/http.dart" as http;

void main() async {
  final client = http.Client();

  // 各出版社のトップページや作品一覧ページからseries_idが含まれていないか再調査
  // React/Nuxtの埋め込みJSONをチェック

  final pages = {
    "少年ジャンプ+": "https://shonenjumpplus.com/",
    "サンデーうぇぶり": "https://www.sunday-webry.com/",
    "コミックDAYS": "https://comic-days.com/",
    "くらげバンチ": "https://kuragebunch.com/",
    // 各出版社の作品一覧/シリーズ一覧ページ
    "ジャンプ+ series": "https://shonenjumpplus.com/series",
    "サンデー series": "https://www.sunday-webry.com/series",
    "コミックDAYS series": "https://comic-days.com/series",
  };

  for (final entry in pages.entries) {
    print("=== " + entry.key + " ===");
    try {
      final response = await client.get(
        Uri.parse(entry.value),
        headers: {"User-Agent": "Mozilla/5.0"},
      ).timeout(const Duration(seconds: 10));

      final body = response.body;

      // rss/series/ を含むURL
      final rssSeriesMatches = RegExp(r"rss/series/\d+").allMatches(body);
      if (rssSeriesMatches.isNotEmpty) {
        final ids = rssSeriesMatches.map((m) => m.group(0)!).toSet().toList();
        print("  rss/series/XXX references: " + ids.length.toString());
        if (ids.isNotEmpty) print("    first: " + ids[0]);
      }

      // __NEXT_DATA__ or __NUXT__ を探す
      for (final pattern in [
        r"__NEXT_DATA__",
        r"__NUXT__",
        r"__INITIAL_STATE__",
      ]) {
        if (body.contains(pattern)) {
          print("  contains: " + pattern);
        }
      }

    } catch (e) {
      print("  ERROR");
    }
    print("");
  }

  client.close();
}
