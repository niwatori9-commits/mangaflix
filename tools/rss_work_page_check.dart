import "package:http/http.dart" as http;

void main() async {
  final client = http.Client();

  // 各出版社のRSS item.linkから作品トップページの構造を調べる
  // ジャンプ+の最初のitemから作品トップURLを推測
  final rssSources = {
    "少年ジャンプ+": "https://shonenjumpplus.com/rss",
    "サンデーうぇぶり": "https://www.sunday-webry.com/rss",
    "コミックDAYS": "https://comic-days.com/rss",
    "くらげバンチ": "https://kuragebunch.com/rss",
  };

  for (final entry in rssSources.entries) {
    print("=== " + entry.key + " ===");
    final rssResponse = await client.get(
      Uri.parse(entry.value),
      headers: {"User-Agent": "MangaKuru/1.0"},
    );
    if (rssResponse.statusCode != 200) { print("RSS error\n"); continue; }

    // 最初のitemのlinkから作品トップURLを推測
    final linkMatch = RegExp(r"<link>([^<]+)</link>").firstMatch(rssResponse.body);
    if (linkMatch == null) { print("no link\n"); continue; }

    final episodeUrl = linkMatch.group(1)!;
    print("episode URL: " + episodeUrl);

    // 作品トップURLを推測
    // ジャンプ+: /episode/{id} -> series?
    // サンデー: /episode/{id}
    // DAYS: /episode/{id}
    // くらげバンチ: /episode/{id}
    // 共通パターン: /episode/xxx から /series/xxx や /title/xxx を試す

    final workUrls = <String>{};
    // episode URLから作品IDを推測
    final episodeIdMatch = RegExp(r"/episode/([0-9]+)").firstMatch(episodeUrl);
    if (episodeIdMatch != null) {
      final id = episodeIdMatch.group(1)!;
      workUrls.add(episodeUrl.replaceAll(RegExp(r"/episode/[0-9]+"), "/series"));
      workUrls.add(episodeUrl.replaceAll(RegExp(r"/episode/[0-9]+"), "/series/$id"));
      workUrls.add(episodeUrl.replaceAll(RegExp(r"/episode/[0-9]+"), "/title"));
    }

    // RSSのlinkタグ（channel.link）から作品ページを推測
    final channelLinkMatch = RegExp(r"<link>([^<]+)</link>").firstMatch(rssResponse.body);
    if (channelLinkMatch != null) {
      workUrls.add(channelLinkMatch.group(1)!);
    }

    // 各作品URLからRSSリンクを探索
    for (final workUrl in workUrls.take(5)) {
      try {
        final pageResponse = await client.get(
          Uri.parse(workUrl),
          headers: {"User-Agent": "Mozilla/5.0"},
        ).timeout(const Duration(seconds: 5));
        if (pageResponse.statusCode == 200) {
          // RSSリンク発見
          final rssLinkMatch = RegExp(r'<link[^>]*type="application/rss\+xml"[^>]*href="([^"]+)"').firstMatch(pageResponse.body);
          if (rssLinkMatch != null) {
            print("  RSS link found: " + rssLinkMatch.group(1)!);
          }
        }
      } catch (_) {}
    }
    print("");
  }

  client.close();
}
