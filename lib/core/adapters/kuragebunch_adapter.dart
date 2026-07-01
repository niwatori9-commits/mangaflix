import "dart:convert";
import "dart:io";
import "package:manga_kuru/core/adapters/source_adapter.dart";

class KuragebunchAdapter implements SourceAdapter {
  @override
  bool canHandle(String url) => url.contains("kuragebunch.com");

  @override
  Future<SourceMetadata?> resolve(String url) async {
    try {
      final client = HttpClient();
      final request = await client.getUrl(Uri.parse(url));
      request.headers.set("User-Agent", "MangaKuru/1.0");
      final response = await request.close().timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) return null;
      final html = await response.transform(utf8.decoder).join();
      client.close();

      // Extract series_id from GigaViewer HTML
      String? seriesId;
      final m1 = RegExp(r'series_id&quot;:&quot;([^&]+)&quot;').firstMatch(html);
      if (m1 != null) seriesId = m1.group(1)!;
      if (seriesId == null) {
        final m2 = RegExp(r'"series_id":"([^"]+)"').firstMatch(html);
        if (m2 != null) seriesId = m2.group(1)!;
      }
      if (seriesId == null || seriesId.isEmpty) return null;

      final feedUrl = "https://kuragebunch.com/rss/series/$seriesId";
      return SourceMetadata(
        title: "くらげバンチ $seriesId",
        originalUrl: url,
        feedUrl: feedUrl,
      );
    } catch (_) {
      return null;
    }
  }
}
