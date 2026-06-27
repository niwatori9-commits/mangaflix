import "package:http/http.dart" as http;
import "package:xml/xml.dart";

void main() async {
  final client = http.Client();

  // 統合RSSのitem.linkと、そのエピソードページから取得したseries_idの関係を分析
  final testUrls = [
    "https://shonenjumpplus.com/rss",
    "https://www.sunday-webry.com/rss",
    "https://comic-days.com/rss",
    "https://kuragebunch.com/rss",
  ];

  for (final rssUrl in testUrls) {
    print("=== " + rssUrl + " ===");
    final response = await client.get(Uri.parse(rssUrl), headers: {"User-Agent": "MangaKuru/1.0"});
    if (response.statusCode != 200) continue;

    final doc = XmlDocument.parse(response.body);
    final items = doc.findAllElements("item").toList();

    // 最初の3件のlinkとguidを確認
    for (int i = 0; i < 3 && i < items.length; i++) {
      final item = items[i];
      final link = item.findElements("link").firstOrNull?.innerText.trim() ?? "";
      final guid = item.findElements("guid").firstOrNull?.innerText.trim() ?? "";
      print("  item[$i].link: " + link);
      if (guid.isNotEmpty) print("        .guid: " + guid);
    }

    // /episode/{id} のIDからseries_idを導出できるか？
    // ジャンプ+のepisode_idとseries_idの関係を確認
    if (rssUrl.contains("shonenjumpplus")) {
      final epIds = items.map((item) {
        final link = item.findElements("link").firstOrNull?.innerText.trim() ?? "";
        return RegExp(r"/episode/(\d+)").firstMatch(link)?.group(1) ?? "";
      }).where((id) => id.isNotEmpty).toSet().toList();
      print("  unique episode_ids: " + epIds.length.toString());

      // 最初と2番目のepisode_idの差分
      if (epIds.length >= 2) {
        final diff = int.parse(epIds[0]) - int.parse(epIds[1]);
        print("  diff between first two: " + diff.toString());
      }
    }
    print("");
  }

  client.close();
}
