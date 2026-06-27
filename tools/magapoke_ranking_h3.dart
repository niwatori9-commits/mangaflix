import "package:http/http.dart" as http;
import "package:html/parser.dart" as parser;

void main() async {
  final client = http.Client();

  final response = await client.get(
    Uri.parse("https://pocket.shonenmagazine.com/ranking"),
    headers: {"User-Agent": "Mozilla/5.0"},
  );

  final doc = parser.parse(response.body);
  
  // h3要素を取得し、その周辺のa要素から作品URLを取得
  final h3s = doc.querySelectorAll("h3");
  print("h3要素数: " + h3s.length.toString());
  
  for (int i = 0; i < h3s.length && i < 25; i++) {
    final h3 = h3s[i];
    final title = h3.text.trim();
    if (title.length < 3) continue;
    
    // 親要素からa[href]を探す
    var parent = h3.parent;
    String? url;
    while (parent != null) {
      final link = parent.querySelector("a[href]");
      if (link != null) {
        final href = link.attributes["href"] ?? "";
        if (href.contains("/title/") || href.contains("/episode/")) {
          url = href;
          break;
        }
      }
      parent = parent.parent;
    }
    
    print("  " + (i+1).toString().padLeft(2) + "位: " + title);
    if (url != null) print("       URL: " + url);
  }

  client.close();
}
