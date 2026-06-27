import "package:http/http.dart" as http;

void main() async {
  final client = http.Client();

  // デッドアカウント(id=02038)のRSSを様々なパターンで試す
  final basePatterns = [
    "/title/02038/rss",
    "/title/02038/feed",
    "/title/02038/atom.xml",
    "/series/02038/rss",
    "/series/02038/feed",
    "/episode/02038/rss",
    "/rss/title/02038",
    "/feed/title/02038",
    "/api/title/02038/rss",
    "/api/series/02038/rss",
  ];

  final fullUrls = [
    "https://pocket.shonenmagazine.com/title/02038/rss.xml",
    "https://pocket.shonenmagazine.com/feed/title/02038",
    "https://pocket.shonenmagazine.com/rss/02038",
    "https://mgpk-cdn.magazinepocket.com/rss/02038",
    "https://mgpk-cdn.magazinepocket.com/title/02038/rss",
  ];

  print("--- 相対パターン ---");
  for (final pattern in basePatterns) {
    final url = "https://pocket.shonenmagazine.com" + pattern;
    try {
      final response = await client.get(Uri.parse(url), headers: {"User-Agent": "MangaKuru/1.0"});
      if (response.statusCode == 200 && RegExp(r"<(rss|feed|channel)").hasMatch(response.body)) {
        print("OK: " + pattern);
      } else if (response.statusCode != 404) {
        print("??: " + pattern + " (" + response.statusCode.toString() + ")");
      }
    } catch (_) {}
  }

  print("\n--- 絶対URL ---");
  for (final url in fullUrls) {
    try {
      final response = await client.get(Uri.parse(url), headers: {"User-Agent": "MangaKuru/1.0"});
      if (response.statusCode == 200) {
        final isRss = RegExp(r"<(rss|feed|channel)").hasMatch(response.body);
        print(url + ": " + response.statusCode.toString() + (isRss ? " (RSS)" : ""));
      } else if (response.statusCode != 404) {
        print(url + ": " + response.statusCode.toString());
      }
    } catch (e) {
      print(url + ": ERROR");
    }
  }

  client.close();
}
