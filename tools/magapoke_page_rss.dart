import "package:http/http.dart" as http;

void main() async {
  final client = http.Client();

  // デッドアカウントの作品トップページ
  final url = "https://pocket.shonenmagazine.com/title/02038";
  
  final response = await client.get(
    Uri.parse(url),
    headers: {"User-Agent": "Mozilla/5.0"},
  );

  final body = response.body;
  print("Status: " + response.statusCode.toString());
  print("Body: " + body.length.toString() + " bytes\n");

  // RSSリンクを探す
  // type="application/rss+xml"
  final rssLinkMatches = RegExp(r'<link[^>]*type="application/rss\+xml"[^>]*href="([^"]+)"').allMatches(body);
  if (rssLinkMatches.isNotEmpty) {
    print("RSS link found:");
    for (final m in rssLinkMatches) {
      print("  " + m.group(1)!);
    }
  } else {
    print("RSS link (application/rss+xml): NOT FOUND");
  }

  // type="application/atom+xml"
  final atomLinkMatches = RegExp(r'<link[^>]*type="application/atom\+xml"[^>]*href="([^"]+)"').allMatches(body);
  if (atomLinkMatches.isNotEmpty) {
    print("Atom link found:");
    for (final m in atomLinkMatches) {
      print("  " + m.group(1)!);
    }
  } else {
    print("Atom link (application/atom+xml): NOT FOUND");
  }

  // 埋め込み/RSS関連のテキストを探す
  if (body.contains("rss") || body.contains("RSS") || body.contains("feed")) {
    final contextMatches = RegExp(r'.{0,100}(rss|RSS|feed|埋め込む).{0,100}', dotAll: true).allMatches(body);
    print("\nRSS/feed mentions:");
    for (final m in contextMatches.take(5)) {
      print("  ..." + m.group(0)!.trim().substring(0, (m.group(0)!.length).clamp(0, 120)) + "...");
    }
  }

  // a要素からrssを含むhref
  final rssHrefMatches = RegExp(r'href="([^"]*rss[^"]*)"').allMatches(body);
  if (rssHrefMatches.isNotEmpty) {
    print("\nhref with 'rss':");
    for (final m in rssHrefMatches.take(10)) {
      print("  " + m.group(1)!);
    }
  }

  client.close();
}
