import 'dart:convert';
import 'package:http/http.dart' as http;

void main() async {
  final client = http.Client();
  
  final response = await client.get(
    Uri.parse('https://pocket.shonenmagazine.com/ranking'),
    headers: {'User-Agent': 'Mozilla/5.0'},
  );
  
  final body = response.body;
  
  // __NEXT_DATA__ を探す
  final scriptMatch = RegExp(r'<script id="__NEXT_DATA__"[^>]*>(.*?)</script>', dotAll: true).firstMatch(body);
  if (scriptMatch != null) {
    final jsonStr = scriptMatch.group(1)!;
    print('__NEXT_DATA__ found: ${jsonStr.length} bytes');
    
    try {
      final data = jsonDecode(jsonStr);
      // props > pageProps を確認
      final props = data['props']?['pageProps'] as Map?;
      if (props != null) {
        print('pageProps keys: ${props.keys.take(20).join(", ")}');
        
        // rankingData, rankings, seriesList などのキーを探す
        for (final key in props.keys) {
          final val = props[key];
          if (val is List && val.isNotEmpty) {
            print('  List候補: $key (${val.length}件)');
            if (val[0] is Map) {
              print('    最初の要素keys: ${(val[0] as Map).keys.take(10).join(", ")}');
            }
          }
        }
        
        // 作品の個別RSS URLを生成するためのseriesIdを探す
        // マガポケの作品RSS: https://pocket.shonenmagazine.com/series/{seriesId}/rss
        for (final key in props.keys) {
          final val = props[key];
          if (val is List) {
            for (final item in val) {
              if (item is Map) {
                final seriesId = item['seriesId'] ?? item['id'] ?? item['series_id'];
                if (seriesId != null && seriesId.toString().length > 5) {
                  print('  → seriesId候補: key=$key, id=$seriesId');
                }
              }
            }
          }
        }
      }
      
      // ルート階層からも探す
      for (final key in data.keys) {
        if (key == 'props') continue;
        final val = data[key];
        if (val is Map || val is List) {
          print('  top-level key: $key (${val.runtimeType})');
        }
      }
      
    } catch (e) {
      print('JSON parse error: $e');
    }
  } else {
    print('__NEXT_DATA__ not found');
    
    // 代わりにscriptタグをすべて確認
    final scripts = RegExp(r'<script[^>]*src="([^"]+)"').allMatches(body);
    for (final s in scripts.take(20)) {
      print('  script: ${s.group(1)}');
    }
  }
  
  client.close();
}
