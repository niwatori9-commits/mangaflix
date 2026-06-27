import 'package:http/http.dart' as http;
import 'package:xml/xml.dart';

void main() async {
  final client = http.Client();
  
  // 各出版社RSSの channel.title と最初の item.enclosure を確認
  final sources = {
    '少年ジャンプ+': 'https://shonenjumpplus.com/rss',
    'サンデーうぇぶり': 'https://www.sunday-webry.com/rss',
    'コミックDAYS': 'https://comic-days.com/rss',
    'くらげバンチ': 'https://kuragebunch.com/rss',
    'マガポケAtom': 'https://pocket.shonenmagazine.com/article/feed',
  };
  
  for (final entry in sources.entries) {
    print('=== ${entry.key} ===');
    try {
      final response = await client.get(
        Uri.parse(entry.value),
        headers: {'User-Agent': 'MangaKuru/1.0'},
      );
      
      if (response.statusCode != 200) {
        print('  HTTP ${response.statusCode}');
        continue;
      }
      
      final doc = XmlDocument.parse(response.body);
      final root = doc.rootElement;
      
      if (root.name.local == 'feed') {
        // Atom: feed > title = サイト名
        final feedTitle = doc.findAllElements('feed').firstOrNull
            ?.findElements('title').firstOrNull?.innerText ?? '';
        print('  feed.title: $feedTitle');
        
        final entries = doc.findAllElements('entry');
        print('  entries: ${entries.length}');
        if (entries.isNotEmpty) {
          final first = entries.first;
          print('  最初のtitle: ${first.findElements("title").firstOrNull?.innerText}');
          print('  最初のlink: ${first.findElements("link").firstOrNull?.getAttribute("href")}');
        }
      } else {
        // RSS: channel > title
        final channelTitle = doc.findAllElements('channel').firstOrNull
            ?.findElements('title').firstOrNull?.innerText ?? '';
        print('  channel.title: $channelTitle');
        
        final items = doc.findAllElements('item');
        print('  items: ${items.length}');
        
        if (items.isNotEmpty) {
          final first = items.first;
          print('  最初のtitle: ${first.findElements("title").firstOrNull?.innerText}');
          print('  最初のlink: ${first.findElements("link").firstOrNull?.innerText}');
          
          // enclosure 確認
          final enclosure = first.findElements('enclosure').firstOrNull;
          if (enclosure != null) {
            print('  enclosure.url: ${enclosure.getAttribute("url")}');
            print('  enclosure.type: ${enclosure.getAttribute("type")}');
          } else {
            print('  enclosure: なし');
          }
          
          // media:content 確認
          final mediaContent = first.findElements('media:content').firstOrNull;
          if (mediaContent != null) {
            print('  media:content.url: ${mediaContent.getAttribute("url")}');
          } else {
            print('  media:content: なし');
          }
        }
      }
    } catch (e) {
      print('  ERROR: $e');
    }
    print('');
  }
  
  client.close();
}
