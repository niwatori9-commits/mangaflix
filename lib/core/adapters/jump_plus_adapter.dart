import 'dart:convert';
import 'dart:io';
import 'package:manga_kuru/core/adapters/source_adapter.dart';

class JumpPlusAdapter implements SourceAdapter {
  @override
  bool canHandle(String url) => url.contains('shonenjumpplus.com');

  @override
  Future<SourceMetadata?> resolve(String url) async {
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

      // Find RSS URL: href="https://shonenjumpplus.com/rss/series/..."
      final hrefMatch = RegExp(
        r'''href=["\']([^"\']*shonenjumpplus\.com/rss/series/\d+)["\']''',
      ).firstMatch(body);
      if (hrefMatch != null) {
        final feedUrl = hrefMatch.group(1)!;
        return SourceMetadata(
          title: _extractTitle(body, url),
          originalUrl: url,
          feedUrl: feedUrl,
        );
      }

      // Fallback: find series page -> navigate to find RSS
      final seriesMatch = RegExp(
        r'shonenjumpplus\.com/series/\d+',
      ).firstMatch(body);
      if (seriesMatch != null) {
        return await resolve('https://${seriesMatch.group(0)!}');
      }
    } catch (_) {}
    return null;
  }

  String _extractTitle(String html, String fallback) {
    final m = RegExp(r'''<title>(.+?)</title>''').firstMatch(html);
    return m != null ? m.group(1)!.trim() : fallback;
  }
}
