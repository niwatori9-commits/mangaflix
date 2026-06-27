import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:xml/xml.dart';
import 'package:html/parser.dart' show parse;

void main() async {
  final client = http.Client();
  
  print('=== マガポケ ランキングページ解析 ===\n');
  
  final response = await client.get(
    Uri.parse('https://pocket.shonenmagazine.com/ranking'),
    headers: {'User-Agent': 'Mozilla/5.0'},
  );
  
  print('Status: ${response.statusCode} (${response.body.length} bytes)\n');
  
  if (response.statusCode != 200) { print('FAILED'); return; }
  
  final document = parse(response.body);
  
  // ランキング作品のリンクを抽出
  final links = document.querySelectorAll('a[href*="/series/"]');
  print('作品リンク候補: ${links.length}');
  
  int count = 0;
  for (final link in links) {
    if (count >= 10) break;
    final href = link.attributes['href'] ?? '';
    final text = link.text.trim();
    // imgのalt属性を取得
    final img = link.querySelector('img');
    final alt = img?.attributes['alt'] ?? '';
    
    if (text.isNotEmpty || alt.isNotEmpty) {
      count++;
      print('  [$count] $alt');
      print('    URL: $href');
    }
  }
  
  // RSSフィードのリンクを探す
  print('\n=== RSSフィードリンク ===');
  final rssLinks = document.querySelectorAll('link[type="application/rss+xml"]');
  for (final link in rssLinks) {
    print('  href: ${link.attributes["href"]}');
  }
  
  // scriptタグ内のJSONデータを探す
  print('\n=== Next.jsデータ ===');
  final scripts = document.querySelectorAll('script[id="__NEXT_DATA__"]');
  for (final script in scripts) {
    print('  __NEXT_DATA__: ${script.text.length} bytes');
    // 作品リスト抽出
    final regex = RegExp(r'"seriesId":"([^"]+)"');
    final matches = regex.allMatches(script.text);
    final ids = matches.map((m) => m.group(1)).toSet().toList();
    print('  seriesId候補: ${ids.take(20).join(", ")}');
    break;
  }
  
  client.close();
}
