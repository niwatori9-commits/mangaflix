import 'package:manga_kuru/core/adapters/source_resolver.dart';
import 'package:manga_kuru/core/adapters/source_adapter.dart';

/// High-level URL-to-feed conversion.
/// Delegates to SourceResolver internally.
class UrlConverter {
  static final SourceResolver _resolver = SourceResolver();

  /// Convert a user-facing URL to a fetchable feed URL.
  /// Throws [UnsupportedUrlException] if no adapter handles the URL.
  /// Throws [ResolveFailedException] if conversion fails.
  static Future<SourceMetadata> resolve(String url) {
    return _resolver.resolve(url);
  }

  /// Simple check if a URL can be handled.
  static bool canHandle(String url) => _resolver.canHandle(url);
}
