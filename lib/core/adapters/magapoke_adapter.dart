import 'package:manga_kuru/core/adapters/source_adapter.dart';

class MagapokeAdapter implements SourceAdapter {
  @override
  bool canHandle(String url) => url.contains('pocket.shonenmagazine.com');

  @override
  Future<SourceMetadata?> resolve(String url) async {
    // Extract titleId: /title/{titleId}/episode/{episodeId}
    // titleId may have leading zeros (e.g. "01768"), parse as int to normalize
    final match = RegExp(r'title/(\d+)').firstMatch(url);
    if (match == null) return null;

    final titleId = int.parse(match.group(1)!).toString();
    // RSS URL: https://mgpk-cdn.magazinepocket.com/static/rss/{titleId}/feed.xml
    final feedUrl =
        'https://mgpk-cdn.magazinepocket.com/static/rss/$titleId/feed.xml';

    return SourceMetadata(
      title: 'Magapoke $titleId',
      originalUrl: url,
      feedUrl: feedUrl,
    );
  }
}
