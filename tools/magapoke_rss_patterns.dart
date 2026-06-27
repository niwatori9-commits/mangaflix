import "package:http/http.dart" as http;

void main() async {
  final client = http.Client();

  // 最初の作品IDでRSSの別パターンを試す
  final ids = ["02038", "02798", "02674"];
  final patterns = [
    "/title/{id}/rss",
    "/title/{id}/feed",
    "/series/{id}/rss",
    "/series/{id}/feed",
    "/episode/{id}/rss",
    "/api/title/{id}/rss",
    "/api/series/{id}/rss",
    "/rss/title/{id}",
  ];

  for (final id in ids) {
    print("--- ID: " + id + " ---");
    for (final pattern in patterns) {
      final url = "https://pocket.shonenmagazine.com" + pattern.replaceAll("{id}", id);
      try {
        final response = await client.get(
          Uri.parse(url),
          headers: {"User-Agent": "MangaKuru/1.0"},
        );
        if (response.statusCode == 200) {
          final xml = response.body;
          if (xml.contains("<rss") || xml.contains("<feed")) {
            final titleMatch = RegExp(r"<title>([^<]+)</title>").firstMatch(xml);
            final title = titleMatch?.group(1) ?? "?";
            print("  OK: " + pattern + " -> " + title);
          } else {
            print("  ??: " + pattern + " (200 but not RSS)");
          }
        }
      } catch (_) {}
    }
  }

  // デッドアカウントのRSS（提示されたもの）を確認
  print("\n--- デッドアカウントRSS確認 ---");
  final deadRssUrl = "https://pocket.shonenmagazine.com/";
  // デッドアカウントのseriesIdは別途調査
  // 代わりに全パターンを広く当たる
  final candidates = [
    "https://pocket.shonenmagazine.com/feed",
    "https://pocket.shonenmagazine.com/rss",
    "https://pocket.shonenmagazine.com/series/rss",
    "https://pocket.shonenmagazine.com/title/rss",
    "https://cdn.shonenmagazine.com/rss",
  ];
  for (final url in candidates) {
    try {
      final response = await client.get(Uri.parse(url), headers: {"User-Agent": "MangaKuru/1.0"});
      print("  " + url + ": " + response.statusCode.toString());
    } catch (e) {
      print("  " + url + ": ERROR");
    }
  }

  client.close();
}
