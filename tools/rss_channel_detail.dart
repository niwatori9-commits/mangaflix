import "package:http/http.dart" as http;
import "package:xml/xml.dart";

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
    if (response.statusCode != 200) { print("HTTP error"); continue; }

    final doc = XmlDocument.parse(response.body);
    final channel = doc.findAllElements("channel").firstOrNull;
    if (channel == null) { print("no channel"); continue; }

    final channelTitle = channel.findElements("title").firstOrNull?.innerText.trim() ?? "";
    final channelDesc = channel.findElements("description").firstOrNull?.innerText.trim() ?? "";
    final channelLink = channel.findElements("link").firstOrNull?.innerText.trim() ?? "";
    print("channel.title: " + channelTitle);
    if (channelDesc.isNotEmpty) print("channel.desc: " + channelDesc.substring(0, (channelDesc.length).clamp(0, 100)));
    print("channel.link: " + channelLink);

    // 最初のitemのauthorとcategory
    final items = doc.findAllElements("item").toList();
    if (items.isNotEmpty) {
      final first = items.first;
      final author = first.findElements("author").firstOrNull?.innerText.trim() ?? "";
      final category = first.findElements("category").firstOrNull?.innerText.trim() ?? "";
      final dcCreator = first.findElements("dc:creator").firstOrNull?.innerText.trim() ?? "";
      if (author.isNotEmpty) print("item[0].author: " + author);
      if (category.isNotEmpty) print("item[0].category: " + category);
      if (dcCreator.isNotEmpty) print("item[0].dc:creator: " + dcCreator);

      // dc:identifierやseries-relatedタグ
      final allChildElements = first.childElements.toList();
      for (final el in allChildElements) {
        final localName = el.name.local;
        if (localName.startsWith("series") || localName.startsWith("work") || localName.startsWith("manga")) {
          print("item[0]." + localName + ": " + el.innerText.trim());
        }
      }
    }
    print("");
  }

  client.close();
}
