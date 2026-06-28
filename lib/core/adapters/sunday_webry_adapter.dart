import 'dart:convert';
import 'dart:io';
import 'package:manga_kuru/core/adapters/source_adapter.dart';

/// Sunday Webry: episode ID != series ID.
/// Needs HTML fetch to find the series RSS feed.
class SundayWebryAdapter implements SourceAdapter {
  // Hardcoded mapping for known episode->series IDs (MVP fallback)
  static const Map<String, String> _knownSeries = {};

  @override
  bool canHandle(String url) => url.contains('sunday-webry.com');

  @override
  Future<SourceMetadata?> resolve(String url) async {
    // Check hardcoded map first
    final epMatch = RegExp(r'episode/(\d+)').firstMatch(url);
    if (epMatch != null) {
      final epId = epMatch.group(1)!;
      if (_knownSeries.containsKey(epId)) {
        final feedUrl =
            'https://www.sunday-webry.com/rss/series/${_knownSeries[epId]}';
        return SourceMetadata(
          title: 'Sunday Webry',
          originalUrl: url,
          feedUrl: feedUrl,
        );
      }
    }

    // Try HTML fetch to find RSS link
    try {
      final client = HttpClient();
      final request = await client.getUrl(Uri.parse(url));
      request.headers.set(
        'User-Agent',
        'Mozilla/5.0 (Windows NT 10.0; Win64; x64)',
      );
      final response = await request.close();
      if (response.statusCode != 200) {
        client.close();
        return null;
      }
      final body = await response.transform(utf8.decoder).join();
      client.close();

      // Pattern 1: <link rel="alternate" type="application/rss+xml" href="...">
      final hrefMatch = RegExp(
        r'''href=["\']([^"\']*sunday-webry\.com/rss/series/\d+)["\']''',
      ).firstMatch(body);
      if (hrefMatch != null) {
        final feedUrl = hrefMatch.group(1)!;
        return SourceMetadata(
          title: _extractTitle(body, url),
          originalUrl: url,
          feedUrl: feedUrl,
        );
      }

      // Pattern 2: direct RSS URL in page
      final rssMatch = RegExp(
        r'https://www\.sunday-webry\.com/rss/series/\d+',
      ).firstMatch(body);
      if (rssMatch != null) {
        return SourceMetadata(
          title: _extractTitle(body, url),
          originalUrl: url,
          feedUrl: rssMatch.group(0)!,
        );
      }
    } catch (_) {}
    return null;
  }

  String _extractTitle(String html, String fallback) {
    final m = RegExp(r'''<title>(.+?)</title>''').firstMatch(html);
    return m != null
        ? m.group(1)!.trim().replaceAll(' | サンデーうぇぶり', '')
        : fallback;
  }
}
