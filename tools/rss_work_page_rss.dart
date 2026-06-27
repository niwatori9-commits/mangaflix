import "package:http/http.dart" as http;

void main() async {
  final client = http.Client();

  // 各出版社の作品エピソードページでRSSリンクを確認
  final testUrls = [
    // ジャンプ+: 猫田びより latest
    "https://shonenjumpplus.com/episode/9253191254640655821",
    // サンデーうぇぶり
    "https://www.sunday-webry.com/episode/12207421983878489541",
    // コミックDAYS
    "https://comic-days.com/episode/12207421983645809853",
    // くらげバンチ
    "https://kuragebunch.com/episode/12207421983825596719",
  ];

  for (final url in testUrls) {
    print("=== " + url + " ===");
    try {
      final response = await client.get(
        Uri.parse(url),
        headers: {"User-Agent": "Mozilla/5.0"},
      ).timeout(const Duration(seconds: 10));

      final body = response.body;

      // RSS link
      final rssMatch = RegExp(r"<link[^>]*type=""application/rss\+xml""[^>]*href=""([^""]+)""").firstMatch(body);
      if (rssMatch != null) {
        print("  RSS: " + rssMatch.group(1)!);
      } else {
        print("  RSS: NOT FOUND");
      }

      // 作品トップページ（/series/xxx や /title/xxx）へのリンク
      final seriesUrlMatch = RegExp(r"https?://[^""]*/(?:series|title|works)/[^""]+").firstMatch(body);
      if (seriesUrlMatch != null) {
        print("  Series URL: " + seriesUrlMatch.group(0)!);
      }

    } catch (e) {
      print("  ERROR: " + e.toString());
    }
    print("");
  }

  client.close();
}
