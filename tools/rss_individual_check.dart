import "package:http/http.dart" as http;
import "package:xml/xml.dart";

void main() async {
  final client = http.Client();

  // 各出版社のエピソードページからRSSリンクを探す
  final testPages = {
    "少年ジャンプ+": "https://shonenjumpplus.com/episode/9253191254640655759",
    "サンデーうぇぶり": "https://www.sunday-webry.com/episode/12207421983878489541",
    "コミックDAYS": "https://comic-days.com/episode/12207421983645809853",
    "くらげバンチ": "https://kuragebunch.com/episode/12207421983825596719",
  };

  for (final entry in testPages.entries) {
    print("=== " + entry.key + " ===");
    try {
      final response = await client.get(
        Uri.parse(entry.value),
        headers: {"User-Agent": "Mozilla/5.0"},
      ).timeout(const Duration(seconds: 10));

      // RSS link
      final rssLinkMatch = RegExp(r"<link[^>]*type=""application/rss\+xml""[^>]*href=""([^""]+)""").firstMatch(response.body);
      if (rssLinkMatch != null) {
        final rssUrl = rssLinkMatch.group(1)!;
        print("RSS link: " + rssUrl);

        // 実際にRSSを取得
        final rssResponse = await client.get(Uri.parse(rssUrl), headers: {"User-Agent": "MangaKuru/1.0"});
        if (rssResponse.statusCode == 200) {
          final doc = XmlDocument.parse(rssResponse.body);
          final channelTitle = doc.findAllElements("channel").firstOrNull
              ?.findElements("title").firstOrNull?.innerText.trim() ?? "";
          print("channel.title: " + channelTitle);

          // （ ）抽出
          final workMatch = RegExp(r"（(.+?)）").firstMatch(channelTitle);
          if (workMatch != null) {
            print("作品名: " + workMatch.group(1)!);
          }

          final items = doc.findAllElements("item").length;
          print("items: " + items.toString());

          // enclosure
          final enc = doc.findAllElements("enclosure").firstOrNull;
          if (enc != null) {
            print("thumbnail: " + (enc.getAttribute("url") ?? "").substring(0, 60) + "...");
          }
        } else {
          print("RSS fetch failed: " + rssResponse.statusCode.toString());
        }
      } else {
        print("RSS link: NOT FOUND");
      }
    } catch (e) {
      print("ERROR: " + e.toString());
    }
    print("");
  }

  client.close();
}
