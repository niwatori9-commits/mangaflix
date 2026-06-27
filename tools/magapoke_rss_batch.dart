import "package:http/http.dart" as http;

void main() async {
  final client = http.Client();

  // ランキング25作品のID一覧
  final ids = [
    "02038", "02798", "02674", "03284", "01890",
    "03192", "02055", "01523", "02628", "02822",
    "01494", "03248", "02602", "01524", "01349",
    "02559", "01379", "01153", "02940", "02218",
    "02679", "01152", "02832", "02208", "01310",
  ];

  int okCount = 0;
  int failCount = 0;

  for (final id in ids) {
    final rssUrl = "https://pocket.shonenmagazine.com/title/" + id + "/rss";
    try {
      final response = await client.get(
        Uri.parse(rssUrl),
        headers: {"User-Agent": "MangaKuru/1.0"},
      );
      if (response.statusCode == 200) {
        okCount++;
        final match = RegExp(r"<title>([^<]+)</title>").firstMatch(response.body);
        final channelTitle = match?.group(1) ?? "?";
        final workMatch = RegExp(r"（(.+?)）").firstMatch(channelTitle);
        final workName = workMatch?.group(1) ?? channelTitle;
        print("OK: /title/" + id + "/rss");
        print("   channel.title: " + channelTitle);
        print("   抽出作品名: " + workName);

        // item数とenclosure
        final items = RegExp(r"<item>").allMatches(response.body).length;
        print("   items: " + items.toString());

        // 最初のenclosure
        final encMatch = RegExp(r'<enclosure[^>]+url="([^"]+)"').firstMatch(response.body);
        if (encMatch != null) print("   thumbnail: OK (" + encMatch.group(1)!.substring(0, 60) + "...)");
        print("");
      } else {
        failCount++;
      }
    } catch (_) {
      failCount++;
    }
  }

  print("=== 結果 ===");
  print("OK: " + okCount.toString() + " / FAIL: " + failCount.toString());

  client.close();
}
