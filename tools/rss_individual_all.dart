import "dart:convert";
import "package:http/http.dart" as http;

// data-gtm-data-layer から series_id を抽出
String? extractSeriesId(String html) {
  final match = RegExp(r"series_id&quot;:&quot;([^&]+)&quot;").firstMatch(html);
  if (match != null) return match.group(1);
  // JSON内のseries_idも試す
  final jsonMatch = RegExp(r'"series_id":"([^"]+)"').firstMatch(html);
  return jsonMatch?.group(1);
}

void main() async {
  final client = http.Client();

  // 各出版社のエピソードページから個別RSSを調査
  final testCases = [
    // ジャンプ+: あっ、悪魔ちゃん
    {"name": "少年ジャンプ+", "episode": "https://shonenjumpplus.com/episode/9253191254640655759"},
    // サンデーうぇぶり
    {"name": "サンデーうぇぶり", "episode": "https://www.sunday-webry.com/episode/12207421983878489541"},
    // コミックDAYS
    {"name": "コミックDAYS", "episode": "https://comic-days.com/episode/12207421983645809853"},
    // くらげバンチ
    {"name": "くらげバンチ", "episode": "https://kuragebunch.com/episode/12207421983825596719"},
  ];

  for (final tc in testCases) {
    print("=== " + tc["name"]! + " ===");
    print("episode: " + tc["episode"]!);

    try {
      final response = await client.get(
        Uri.parse(tc["episode"]!),
        headers: {"User-Agent": "Mozilla/5.0"},
      ).timeout(const Duration(seconds: 10));

      // series_id抽出
      final seriesId = extractSeriesId(response.body);
      if (seriesId == null) {
        print("series_id: NOT FOUND");
        print("");
        continue;
      }
      print("series_id: " + seriesId);

      // 個別RSSのURLパターンを複数試す
      final rssCandidates = <String>[];
      final siteBase = Uri.parse(tc["episode"]!).origin;

      // パターン1: /rss/series/{seriesId}
      rssCandidates.add(siteBase + "/rss/series/" + seriesId);
      // パターン2: /series/{seriesId}/rss
      rssCandidates.add(siteBase + "/series/" + seriesId + "/rss");
      // パターン3: /rss/{seriesId}
      rssCandidates.add(siteBase + "/rss/" + seriesId);

      String? foundRssUrl;
      for (final rssUrl in rssCandidates) {
        try {
          final rssRes = await client.get(
            Uri.parse(rssUrl),
            headers: {"User-Agent": "MangaKuru/1.0"},
          );
          if (rssRes.statusCode == 200 && rssRes.body.contains("<rss")) {
            foundRssUrl = rssUrl;
            break;
          }
        } catch (_) {}
      }

      if (foundRssUrl != null) {
        print("RSS URL: " + foundRssUrl);
        // channel.titleから作品名抽出
        final ctMatch = RegExp(r"<title>([^<]+)</title>").firstMatch(response.body);
        // 実際のRSSから取得
        final rssRes2 = await client.get(Uri.parse(foundRssUrl), headers: {"User-Agent": "MangaKuru/1.0"});
        final ctMatch2 = RegExp(r"<title>([^<]+)</title>").firstMatch(rssRes2.body);
        if (ctMatch2 != null) {
          final channelTitle = ctMatch2.group(1)!;
          final workMatch = RegExp(r"（(.+?)）").firstMatch(channelTitle);
          print("channel.title: " + channelTitle);
          if (workMatch != null) print("作品名: " + workMatch.group(1)!);
        }
      } else {
        print("RSS: NOT FOUND");
      }
    } catch (e) {
      print("ERROR: " + e.toString());
    }
    print("");
  }

  client.close();
}
