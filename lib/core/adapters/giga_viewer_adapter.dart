import "dart:convert";
import "dart:io";
import "package:manga_kuru/core/adapters/source_adapter.dart";

/// Generic adapter for GigaViewer-based manga sites.
/// GigaViewer is used by 18+ companies / 28+ services (e.g., Jump+, Comic Days,
/// Tonari no YJ, Kuragebunch, and many more).
///
/// Episode URL pattern: {domain}/episode/{numeric_id}
/// RSS URL pattern: {domain}/rss/series/{series_id}
///
/// This adapter extracts the series_id from the episode page HTML
/// and constructs the corresponding RSS URL.
class GigaViewerAdapter implements SourceAdapter {
  @override
  bool canHandle(String url) => RegExp(r"/episode/\d{5,}").hasMatch(url);

  @override
  Future<SourceMetadata?> resolve(String url) async {
    try {
      final uri = Uri.parse(url);
      final origin = "${uri.scheme}://${uri.host}";
      final client = HttpClient();
      try {
        final request = await client.getUrl(uri);
        request.headers.set("User-Agent", "MangaKuru/1.0");
        final response = await request.close().timeout(const Duration(seconds: 10));
        if (response.statusCode != 200) return null;
        final html = await response.transform(utf8.decoder).join();

        String? seriesId;
        // Pattern 1: data-gtm-data-layer (HTML-encoded JSON)
        final m1 = RegExp(r"series_id&quot;:&quot;([^&]+)&quot;").firstMatch(html);
        if (m1 != null) seriesId = m1.group(1)!;
        // Pattern 2: JSON in script tag
        if (seriesId == null) {
          final m2 = RegExp(r'"series_id":"([^"]+)"').firstMatch(html);
          if (m2 != null) seriesId = m2.group(1)!;
        }
        // Pattern 3: data-series-hash attribute
        if (seriesId == null) {
          final m3 = RegExp(r'data-series-hash="([^"]+)"').firstMatch(html);
          if (m3 != null) seriesId = m3.group(1)!;
        }
        if (seriesId == null || seriesId.isEmpty) {
          // Fallback: try site-wide RSS
          final fallbackUrl = "$origin/rss";
          return SourceMetadata(
            title: "GigaViewer",
            originalUrl: url,
            feedUrl: fallbackUrl,
          );
        }

        final feedUrl = "$origin/rss/series/$seriesId";
        return SourceMetadata(
          title: "GigaViewer $seriesId",
          originalUrl: url,
          feedUrl: feedUrl,
        );
      } finally {
        client.close();
      }
    } catch (_) {
      return null;
    }
  }
}


