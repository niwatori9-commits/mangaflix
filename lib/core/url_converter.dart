import 'dart:convert';
import 'dart:io';

class UrlConverter {
  /// Convert a user-facing URL to a fetchable feed URL.
  /// Handles known publisher URL patterns.
  static Future<String> toFeedUrl(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return url;

    // Jump+ episode URL -> RSS conversion
    if (uri.host.contains('shonenjumpplus.com')) {
      final rss = await _convertJumpPlus(url);
      if (rss != url) return rss;
    }

    // Already looks like a feed URL
    if (url.contains('.xml') ||
        url.contains('/rss/') ||
        url.contains('/feed/')) {
      return url;
    }

    return url;
  }

  /// Extract series RSS feed from a Jump+ episode page.
  static Future<String> _convertJumpPlus(String url) async {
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
        return url;
      }
      final body = await response.transform(utf8.decoder).join();
      client.close();

      // Pattern 1: <link rel="alternate" type="application/rss+xml" href="...">
      final hrefMatch = RegExp(
        r'''href=["\']([^"\']*shonenjumpplus\.com/rss/series/\d+)["\']''',
      ).firstMatch(body);
      if (hrefMatch != null) return hrefMatch.group(1)!;

      // Pattern 2: direct RSS URL in page
      final rssMatch = RegExp(
        r'https://shonenjumpplus\.com/rss/series/\d+',
      ).firstMatch(body);
      if (rssMatch != null) return rssMatch.group(0)!;

      // Pattern 3: series page URL -> try to navigate there
      final seriesMatch = RegExp(
        r'shonenjumpplus\.com/series/\d+',
      ).firstMatch(body);
      if (seriesMatch != null) {
        return await _convertJumpPlus('https://${seriesMatch.group(0)!}');
      }
    } catch (_) {}
    return url;
  }
}
