import 'dart:convert';
import 'dart:io';
import 'package:manga_kuru/core/adapters/source_adapter.dart';

/// Tonari no Young Jump: episode page URL -> series RSS feed.
/// Same GigaViewer platform as Jump+/Comic DAYS.
class TonariNoYjAdapter implements SourceAdapter {
  @override
  bool canHandle(String url) => url.contains('tonarinoyj.jp');

  @override
  Future<SourceMetadata?> resolve(String url) async {
    try {
      // If already an RSS URL, return directly
      final rssMatch = RegExp(r'/rss/series/(\d+)').firstMatch(url);
      if (rssMatch != null) {
        final seriesId = rssMatch.group(1)!;
        return SourceMetadata(
          title: 'Tonari no YJ',
          originalUrl: 'https://tonarinoyj.jp/episode/$seriesId',
          feedUrl: url,
        );
      }

      // Fetch episode page to extract series_id
      final client = HttpClient();
      final request = await client.getUrl(Uri.parse(url));
      request.headers.set('User-Agent', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)');
      final response = await request.close();
      if (response.statusCode != 200) {
        client.close();
        return null;
      }
      final body = await response.transform(utf8.decoder).join();
      client.close();

      // Extract series_id from data-gtm-data-layer (GigaViewer format)
      final seriesMatch = RegExp(
        r'series_id&quot;:&quot;(\d+)&quot;',
      ).firstMatch(body);
      if (seriesMatch == null) return null;

      final seriesId = seriesMatch.group(1)!;
      final feedUrl = 'https://tonarinoyj.jp/rss/series/$seriesId';
      final title = _extractTitle(body, 'Tonari no YJ');

      return SourceMetadata(
        title: title,
        originalUrl: url,
        feedUrl: feedUrl,
      );
    } catch (_) {
      return null;
    }
  }

  String _extractTitle(String html, String fallback) {
    final m = RegExp(r'''<title>(.+?)</title>''').firstMatch(html);
    if (m == null) return fallback;
    final raw = m.group(1)!.trim();
    // "作品名 | となりのヤングジャンプ" 形式
    final pipeIdx = raw.indexOf(' | ');
    return pipeIdx > 0 ? raw.substring(0, pipeIdx) : raw;
  }
}
