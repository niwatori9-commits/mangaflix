import "package:http/http.dart" as http;

void main() async {
  final client = http.Client();

  final response = await client.get(
    Uri.parse("https://pocket.shonenmagazine.com/ranking"),
    headers: {"User-Agent": "Mozilla/5.0"},
  );

  final body = response.body;
  
  // 25作品あるので、各作品のブロックを探す
  // ランキングの構造: 大体<li>や<div>で1作品ずつ
  // data属性やclass名から作品情報ブロックを抽出
  
  // data-series-id や data-title-id のパターン
  for (final attr in ["data-series-id", "data-title-id", "data-work-id", "data-manga-id"]) {
    final matches = RegExp(attr + r'="([^"]+)"').allMatches(body);
    if (matches.isNotEmpty) {
      print(attr + " (" + matches.length.toString() + "件):");
      for (final m in matches.take(5)) {
        print("  " + m.group(1)!);
      }
      break;
    }
  }
  
  // class名から作品ブロック特定
  final classMatches = RegExp(r'class="([^"]*ranking[^"]*)"').allMatches(body);
  if (classMatches.isNotEmpty) {
    print("\nranking class (" + classMatches.length.toString() + "件):");
    for (final m in classMatches.take(5)) {
      print("  " + m.group(1)!);
    }
  }
  
  // h2 / h3 のタイトル
  final headingMatches = RegExp(r'<h[23][^>]*>([^<]+)</h[23]>').allMatches(body);
  print("\nh2/h3 texts (" + headingMatches.length.toString() + "件):");
  for (final m in headingMatches.take(20)) {
    final text = m.group(1)!.trim();
    if (text.length > 2 && text.length < 60) {
      print("  " + text);
    }
  }
  
  // sectionタグ
  final sectionMatches = RegExp(r'<section[^>]*class="([^"]+)"').allMatches(body);
  print("\nsection classes (" + sectionMatches.length.toString() + "件):");
  for (final m in sectionMatches.take(10)) {
    print("  " + m.group(1)!);
  }

  client.close();
}
