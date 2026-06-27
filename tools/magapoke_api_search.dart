import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

void main() async {
  final client = http.Client();
  
  // マガポケの内部APIを調査
  final apis = [
    'https://pocket.shonenmagazine.com/api/ranking',
    'https://pocket.shonenmagazine.com/api/series/ranking',
    'https://api.pocket.shonenmagazine.com/ranking',
    'https://pocket.shonenmagazine.com/_api/ranking',
    // Nuxt.js系
    'https://pocket.shonenmagazine.com/_nuxt/api/ranking',
  ];
  
  for (final url in apis) {
    stdout.write('$url: ');
    try {
      final response = await client.get(
        Uri.parse(url),
        headers: {
          'User-Agent': 'Mozilla/5.0',
          'Accept': 'application/json',
          'X-Requested-With': 'XMLHttpRequest',
        },
      );
      if (response.statusCode == 200) {
        final body = response.body.trimLeft();
        if (body.startsWith('{') || body.startsWith('[')) {
          try {
            final json = jsonDecode(body);
            if (json is List) {
              print('✅ JSON配列 (${json.length}件)');
              if (json.isNotEmpty && json[0] is Map) {
                print('   keys: ${(json[0] as Map).keys.take(10).join(", ")}');
              }
            } else if (json is Map) {
              print('✅ JSONオブジェクト (keys: ${json.keys.take(15).join(", ")})');
            }
          } catch (_) {
            print('⚠️ 200だがJSONパース失敗');
          }
        } else {
          print('ℹ️ 非JSON (${body.substring(0, 80)})');
        }
      } else {
        print('❌ HTTP ${response.statusCode}');
      }
    } catch (e) {
      print('❌ $e');
    }
  }
  
  // トップページの __NUXT__ データを確認
  print('\n=== トップページの埋め込みJSON ===');
  final response = await client.get(
    Uri.parse('https://pocket.shonenmagazine.com/'),
    headers: {'User-Agent': 'Mozilla/5.0'},
  );
  
  // window.__NUXT__ のパターン
  final nuxtMatch = RegExp(r'window\.__NUXT__\s*=\s*({.*?});', dotAll: true).firstMatch(response.body);
  if (nuxtMatch != null) {
    print('✅ window.__NUXT__ 発見 (${nuxtMatch.group(1)!.length} chars)');
  } else {
    print('❌ window.__NUXT__ なし');
  }
  
  // ランキングページの埋め込みJSON
  final rankingResponse = await client.get(
    Uri.parse('https://pocket.shonenmagazine.com/ranking'),
    headers: {'User-Agent': 'Mozilla/5.0'},
  );
  
  final nuxtMatch2 = RegExp(r'window\.__NUXT__\s*=\s*({.*?});', dotAll: true).firstMatch(rankingResponse.body);
  if (nuxtMatch2 != null) {
    print('✅ ランキングページ window.__NUXT__ 発見 (${nuxtMatch2.group(1)!.length} chars)');
    try {
      final json = jsonDecode(nuxtMatch2.group(1)!);
      print('keys: ${json.keys.take(15).join(", ")}');
    } catch (_) {}
  } else {
    print('❌ ランキングページ window.__NUXT__ なし');
  }
  
  client.close();
}
