import "package:http/http.dart" as http;
import "package:xml/xml.dart";

void main() async {
  final client = http.Client();

  final sources = {
    "少年ジャンプ+": "https://shonenjumpplus.com/rss",
    "サンデーうぇぶり": "https://www.sunday-webry.com/rss",
    "コミックDAYS": "https://comic-days.com/rss",
    "くらげバンチ": "https://kuragebunch.com/rss",
  };

  for (final entry in sources.entries) {
    print("=== " + entry.key + " ===");
    final response = await client.get(
      Uri.parse(entry.value),
      headers: {"User-Agent": "MangaKuru/1.0"},
    );
    if (response.statusCode != 200) { print("error\n"); continue; }

    final doc = XmlDocument.parse(response.body);
    final items = doc.findAllElements("item").toList();

    // 最初の3件のlinkを確認
    for (int i = 0; i < 3 && i < items.length; i++) {
      final link = items[i].findElements("link").firstOrNull?.innerText.trim() ?? "";
      print("  item[" + i.toString() + "].link: " + link);
    }

    // 作品トップっぽいURL（/series/ や /title/ を含むか）
    for (final item in items) {
      final link = item.findElements("link").firstOrNull?.innerText.trim() ?? "";
      if (link.contains("/series/") || link.contains("/title/") || link.contains("/works/")) {
        print("  work URL found: " + link);
        // このURLからRSSを探す
        try {
          final pageRes = await client.get(
            Uri.parse(link),
            headers: {"User-Agent": "Mozilla/5.0"},
          ).timeout(const Duration(seconds: 5));
          if (pageRes.statusCode == 200) {
            final rssMatch = RegExp(r"type=""application/rss\+xml""[^>]*href=""([^""]+)""").firstMatch(pageRes.body);
            if (rssMatch != null) {
              print("    RSS: " + rssMatch.group(1)!);
            }
          }
        } catch (_) {}
        break;
      }
    }
    print("");
  }

  client.close();
}
