import 'package:http/http.dart' as http;

void main() async {
  final client = http.Client();
  
  final response = await client.get(
    Uri.parse('https://pocket.shonenmagazine.com/ranking'),
    headers: {'User-Agent': 'Mozilla/5.0'},
  );
  
  final body = response.body;
  
  // /series/xxx パターン
  final seriesUrlMatches = RegExp(r'/series/([a-zA-Z0-9_-]+)').allMatches(body);
  final seriesIds = seriesUrlMatches.map((m) => m.group(1)!).toSet().toList();
  print('/series/xxx パターン (' + seriesIds.length.toString() + '件):');
  for (final id in seriesIds.take(20)) {
    print('  $id');
  }
  
  // 個別RSSの存在確認
  print('\n=== 個別RSS存在確認 ===');
  for (final id in seriesIds.take(5)) {
    final rssUrl = 'https://pocket.shonenmagazine.com/series/$id/rss';
    try {
      final rssResponse = await client.get(
        Uri.parse(rssUrl),
        headers: {'User-Agent': 'MangaKuru/1.0'},
      );
      if (rssResponse.statusCode == 200) {
        final xml = rssResponse.body;
        final channelTitleMatch = RegExp(r'<title>([^<]+)</title>').firstMatch(xml);
        final title = channelTitleMatch?.group(1) ?? '不明';
        print('  OK: $rssUrl');
        print('     channel.title: $title');
      } else {
        print('  FAIL: $rssUrl (' + rssResponse.statusCode.toString() + ')');
      }
    } catch (e) {
      print('  FAIL: $rssUrl ($e)');
    }
  }
  
  client.close();
}
