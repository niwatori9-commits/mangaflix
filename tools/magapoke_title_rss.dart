import "package:http/http.dart" as http;

void main() async {
  final client = http.Client();

  final response = await client.get(
    Uri.parse("https://pocket.shonenmagazine.com/ranking"),
    headers: {"User-Agent": "Mozilla/5.0"},
  );

  final body = response.body;

  // /title/xxx のパターンを探す
  final titleMatches = RegExp(r'/title/([0-9]+)').allMatches(body);
  final titleIds = titleMatches.map((m) => m.group(1)!).toSet().toList();
  print("/title/xxx IDs (" + titleIds.length.toString() + "):");
  for (final id in titleIds.take(20)) {
    print("  " + id);
  }

  // 作品RSSの存在確認: 最初の3作品
  print("\n=== 個別RSS確認 ===");
  for (final id in titleIds.take(3)) {
    final rssUrl = "https://pocket.shonenmagazine.com/title/" + id + "/rss";
    try {
      final rssResponse = await client.get(
        Uri.parse(rssUrl),
        headers: {"User-Agent": "MangaKuru/1.0"},
      );
      if (rssResponse.statusCode == 200) {
        final xml = rssResponse.body;
        final channelTitleMatch = RegExp(r"<channel>[\s\S]*?<title>([^<]+)</title>").firstMatch(xml);
        final title = channelTitleMatch?.group(1) ?? "不明";
        print("  OK: /title/" + id);
        print("     channel.title: " + title);
        // 作品名抽出
        final workMatch = RegExp(r"（(.+?)）").firstMatch(title);
        if (workMatch != null) {
          print("     抽出作品名: " + workMatch.group(1)!);
        }
      } else {
        print("  FAIL: /title/" + id + "/rss (" + rssResponse.statusCode.toString() + ")");
      }
    } catch (e) {
      print("  FAIL: /title/" + id + " (" + e.toString() + ")");
    }
  }

  client.close();
}
