/// Result of resolving a URL to a feed source.
class SourceMetadata {
  final String title;
  final String originalUrl;
  final String feedUrl;
  const SourceMetadata({
    required this.title,
    required this.originalUrl,
    required this.feedUrl,
  });
}

/// Interface for site-specific URL-to-RSS/feed conversion.
abstract class SourceAdapter {
  bool canHandle(String url);
  Future<SourceMetadata?> resolve(String url);
}
