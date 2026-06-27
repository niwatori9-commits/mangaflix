import "package:http/http.dart" as http;
import "package:xml/xml.dart";

void main() async {
  final client = http.Client();

  // ジャンプ+のエピソードページからseries_idを抽出して個別RSSを取得
  final episodeUrl = "https://shonenjumpplus.com/episode/9253191254640655759";
  print("=== ジャンプ+ 個別RSS確認 ===\n");

  final response = await client.get(
    Uri.parse(episodeUrl),
    headers: {"User-Agent": "Mozilla/5.0"},
  );

  // series_idを抽出
  final seriesIdMatch = RegExp(r'"series_id":"([^"]+)"').firstMatch(response.body);
  if (seriesIdMatch == null) {
    print("series_id: NOT FOUND");
    return;
  }

  final seriesId = seriesIdMatch.group(1)!;
  print("series_id: " + seriesId);

  // 個別RSSを取得
  final rssUrl = "https://shonenjumpplus.com/rss/series/" + seriesId;
  print("RSS URL: " + rssUrl);

  final rssResponse = await client.get(
    Uri.parse(rssUrl),
    headers: {"User-Agent": "MangaKuru/1.0"},
  );

  if (rssResponse.statusCode == 200) {
    final doc = XmlDocument.parse(rssResponse.body);
    final channelTitle = doc.findAllElements("channel").firstOrNull
        ?.findElements("title").firstOrNull?.innerText.trim() ?? "";
    print("\nchannel.title: " + channelTitle);

    final workMatch = RegExp(r"（(.+?)）").firstMatch(channelTitle);
    if (workMatch != null) print("作品名: " + workMatch.group(1)!);

    final items = doc.findAllElements("item").length;
    print("items: " + items.toString());

    final firstItem = doc.findAllElements("item").firstOrNull;
    if (firstItem != null) {
      print("最新話: " + (firstItem.findElements("title").firstOrNull?.innerText.trim() ?? ""));
      print("author: " + (firstItem.findElements("author").firstOrNull?.innerText.trim() ?? ""));
      final enc = firstItem.findElements("enclosure").firstOrNull;
      if (enc != null) {
        print("thumbnail: " + (enc.getAttribute("url") ?? "").substring(0, 60) + "...");
      }
    }
  } else {
    print("RSS fetch failed: " + rssResponse.statusCode.toString());
  }

  // 他の作品でも確認
  print("\n=== 他の作品の個別RSS ===");
  final otherEpisodes = [
    "https://shonenjumpplus.com/episode/9253191254640655821", // 猫田びより
    "https://shonenjumpplus.com/episode/9253191254640655710", // 魔都精兵のスレイブ
  ];

  for (final epUrl in otherEpisodes) {
    final res = await client.get(Uri.parse(epUrl), headers: {"User-Agent": "Mozilla/5.0"});
    final sid = RegExp(r'"series_id":"([^"]+)"').firstMatch(res.body)?.group(1) ?? "";
    if (sid.isNotEmpty) {
      final rss = "https://shonenjumpplus.com/rss/series/" + sid;
      final rssRes = await client.get(Uri.parse(rss), headers: {"User-Agent": "MangaKuru/1.0"});
      if (rssRes.statusCode == 200) {
        final doc = XmlDocument.parse(rssRes.body);
        final ct = doc.findAllElements("channel").firstOrNull
            ?.findElements("title").firstOrNull?.innerText.trim() ?? "";
        final wm = RegExp(r"（(.+?)）").firstMatch(ct);
        print("OK: " + (wm?.group(1) ?? ct) + " (seriesId=" + sid + ")");
      }
    }
  }

  client.close();
}
