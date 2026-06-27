import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:xml/xml.dart';

void main() async {
  final client = http.Client();
  
  final url = 'https://pocket.shonenmagazine.com/article/feed';
  print('=== マガポケAtomフィード確認 ===');
  print('URL: $url');
  
  final response = await client.get(
    Uri.parse(url),
    headers: {'User-Agent': 'MangaKuru/1.0'},
  );
  
  print('Status: ${response.statusCode}');
  final doc = XmlDocument.parse(response.body);
  final entries = doc.findAllElements('entry');
  print('記事数: ${entries.length}');
  print('');
  
  // 最初の5件の構造を詳しく見る
  int count = 0;
  for (final entry in entries) {
    if (count >= 5) break;
    count++;
    
    final title = entry.findElements('title').firstOrNull?.innerText ?? '無題';
    final link = entry.findElements('link').firstOrNull?.getAttribute('href');
    final updated = entry.findElements('updated').firstOrNull?.innerText;
    final published = entry.findElements('published').firstOrNull?.innerText;
    final summary = entry.findElements('summary').firstOrNull?.innerText ?? '';
    final authorName = entry.findElements('author').firstOrNull
        ?.findElements('name').firstOrNull?.innerText ?? '';
    
    print('[$count] $title');
    print('   link: $link');
    print('   updated: $updated');
    print('   published: $published');
    print('   author: $authorName');
    
    // 画像抽出
    final imgMatch = RegExp(r'<img[^>]+src="([^"]+)"').firstMatch(summary);
    if (imgMatch != null) {
      print('   image: ${imgMatch.group(1)}');
    }
    print('');
  }
  
  // RSSとAtomの両方に対応できるように、entryとitemの要素名を確認
  print('=== フィード情報 ===');
  final root = doc.rootElement;
  print('ルート要素: ${root.name.local}');
  if (root.name.local == 'feed') {
    final feedTitle = root.findElements('title').firstOrNull?.innerText ?? '';
    print('フィードタイトル: $feedTitle');
  }
  
  client.close();
}
