import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:xml/xml.dart';

String? extractWorkTitleFromChannel(String channelTitle) {
  if (channelTitle.isEmpty) return null;
  final match = RegExp(r'（(.+?)）').firstMatch(channelTitle);
  if (match != null) {
    final extracted = match.group(1)!.trim();
    if (extracted.isNotEmpty) return extracted;
  }
  return null;
}

void main() async {
  final client = http.Client();
  
  final sources = {
    '少年ジャンプ+': 'https://shonenjumpplus.com/rss',
    'サンデーうぇぶり': 'https://www.sunday-webry.com/rss',
    'コミックDAYS': 'https://comic-days.com/rss',
    'くらげバンチ': 'https://kuragebunch.com/rss',
    'マガポケAtom': 'https://pocket.shonenmagazine.com/article/feed',
  };
  
  print('=== channel.title 解析 ===\n');
  
  for (final entry in sources.entries) {
    stdout.write('${entry.key}: ');
    try {
      final response = await client.get(
        Uri.parse(entry.value),
        headers: {'User-Agent': 'MangaKuru/1.0'},
      );
      if (response.statusCode != 200) { print('HTTP ${response.statusCode}'); continue; }
      
      final doc = XmlDocument.parse(response.body);
      final root = doc.rootElement;
      
      String? channelTitle;
      int itemCount = 0;
      
      if (root.name.local == 'feed') {
        channelTitle = doc.findAllElements('feed').firstOrNull
            ?.findElements('title').firstOrNull?.innerText.trim();
        itemCount = doc.findAllElements('entry').length;
      } else {
        channelTitle = doc.findAllElements('channel').firstOrNull
            ?.findElements('title').firstOrNull?.innerText.trim();
        itemCount = doc.findAllElements('item').length;
      }
      
      print('"$channelTitle" ($itemCount items)');
      
      final workTitle = extractWorkTitleFromChannel(channelTitle ?? '');
      if (workTitle != null) {
        print('  → 抽出作品名: "$workTitle" ✅');
      } else {
        print('  → （）内なし: 出版社名として扱う');
      }
      print('');
    } catch (e) {
      print('ERROR: $e\n');
    }
  }
  
  client.close();
}
