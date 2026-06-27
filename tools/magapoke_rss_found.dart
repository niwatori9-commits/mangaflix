import "package:http/http.dart" as http;

void main() async {
  final client = http.Client();

  // 発見したRSSの内容を確認
  final rssUrl = "https://mgpk-cdn.magazinepocket.com/static/rss/2038/feed.xml";
  
  final response = await client.get(
    Uri.parse(rssUrl),
    headers: {"User-Agent": "MangaKuru/1.0"},
  );

  print("Status: " + response.statusCode.toString());
  
  if (response.statusCode == 200) {
    final body = response.body;
    
    // channel.title
    final channelMatch = RegExp(r"<title>([^<]+)</title>").firstMatch(body);
    print("channel.title: " + (channelMatch?.group(1) ?? "?"));
    
    // 作品名抽出
    final workMatch = RegExp(r"（(.+?)）").firstMatch(channelMatch?.group(1) ?? "");
    if (workMatch != null) print("抽出作品名: " + workMatch.group(1)!);
    
    // 件数
    final items = RegExp(r"<item>").allMatches(body).length;
    print("items: " + items.toString());
    
    // 最初のitem
    final firstTitle = RegExp(r"<item>[\s\S]*?<title>([^<]+)</title>").firstMatch(body);
    if (firstTitle != null) print("最新話: " + firstTitle.group(1)!);
    
    // enclosure
    final encMatch = RegExp(r"<enclosure[^>]+url=""([^""]+)""").firstMatch(body);
    if (encMatch != null) print("thumbnail: " + encMatch.group(1)!);
    
    // author
    final authorMatch = RegExp(r"<author>([^<]+)</author>").firstMatch(body);
    if (authorMatch != null) print("author: " + authorMatch.group(1)!);
    
    // pubDate
    final pubDateMatch = RegExp(r"<pubDate>([^<]+)</pubDate>").firstMatch(body);
    if (pubDateMatch != null) print("pubDate: " + pubDateMatch.group(1)!);
  }

  // 複数作品のRSSも確認
  print("\n=== 複数作品RSS確認 ===");
  final ids = ["02038", "02798", "02674"]; // titleページのID
  for (final id in ids) {
    final rssId = int.parse(id).toString(); // "02038" -> "2038"
    final url = "https://mgpk-cdn.magazinepocket.com/static/rss/" + rssId + "/feed.xml";
    try {
      final res = await client.get(Uri.parse(url), headers: {"User-Agent": "MangaKuru/1.0"});
      if (res.statusCode == 200) {
        final cm = RegExp(r"<title>([^<]+)</title>").firstMatch(res.body);
        final wm = RegExp(r"（(.+?)）").firstMatch(cm?.group(1) ?? "");
        print("OK: title=$id -> RSS id=$rssId -> " + (wm?.group(1) ?? cm?.group(1) ?? "?"));
      } else {
        print("FAIL: title=$id -> RSS id=$rssId (" + res.statusCode.toString() + ")");
      }
    } catch (e) {
      print("FAIL: title=$id -> RSS id=$rssId (ERROR)");
    }
  }

  client.close();
}
