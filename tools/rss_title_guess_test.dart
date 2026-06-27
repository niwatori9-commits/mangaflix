import "package:http/http.dart" as http;
import "package:xml/xml.dart";

/// RSSのitem.titleから作品名を軽量推測する
/// 出版社統合RSSではitem.titleに「話数 + 作品名」が含まれることが多い
String? guessWorkTitleFromItem(String itemTitle) {
  if (itemTitle.isEmpty) return null;

  // パターン1: "[第XX話]作品名" 形式（ジャンプ+）
  // "[第4歩目]あっ、悪魔ちゃん" -> "あっ、悪魔ちゃん"
  var match = RegExp(r"^\[.+?\]\s*(.+)$").firstMatch(itemTitle);
  if (match != null) {
    final name = match.group(1)!.trim();
    if (name.isNotEmpty && name.length > 1) return name;
  }

  // パターン2: "第XX話 作品名" 形式（コミックDAYS、くらげバンチ）
  // "第８９話　逃走" -> "逃走"（話数が作品名の一部で誤爆リスク）
  // これは危険なのでパターン1のみ採用

  // パターン3: "第XX回 作品名"
  match = RegExp(r"^第[^\s]+\s+(.+)$").firstMatch(itemTitle);
  if (match != null) {
    final name = match.group(1)!.trim();
    if (name.isNotEmpty && name.length > 1) return name;
  }

  return null;
}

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
    if (response.statusCode != 200) { print("HTTP error\n"); continue; }

    final doc = XmlDocument.parse(response.body);
    final items = doc.findAllElements("item").toList();

    // 作品名をitem.titleから推測
    final nameCounts = <String, int>{};
    for (final item in items) {
      final itemTitle = item.findElements("title").firstOrNull?.innerText.trim() ?? "";
      final guessed = guessWorkTitleFromItem(itemTitle);
      if (guessed != null) {
        nameCounts[guessed] = (nameCounts[guessed] ?? 0) + 1;
      }
    }

    // 頻出順にソート
    final sorted = nameCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    print("推測された作品名（上位10）:");
    for (final e in sorted.take(10)) {
      print("  " + e.key + " (" + e.value.toString() + "件)");
    }
    if (sorted.isEmpty) print("  (推測不能)");
    print("");
  }

  client.close();
}
