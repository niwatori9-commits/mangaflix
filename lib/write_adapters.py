import os

base = "C:/Users/JUKK/Documents/Codex/2026-06-27/flutter-mvp-mvp-flutter-rss-cloud-2/manga_kuru"
adapter_dir = base + "/lib/core/adapters"

# 1. SourceAdapter interface + SourceMetadata
with open(adapter_dir + "/source_adapter.dart", "w", encoding="utf-8") as f:
    f.write(r"""/// Result of resolving a URL to a feed source.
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
""")

# 2. JumpPlusAdapter
with open(adapter_dir + "/jump_plus_adapter.dart", "w", encoding="utf-8") as f:
    f.write(r"""import 'dart:convert';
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
      request.headers.set('User-Agent', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)');
      final response = await request.close();
      if (response.statusCode != 200) { client.close(); return null; }
      final body = await response.transform(utf8.decoder).join();
      client.close();

      // Find RSS URL: href="https://shonenjumpplus.com/rss/series/..."
      final hrefMatch = RegExp(r'''href=["\']([^"\']*shonenjumpplus\.com/rss/series/\d+)["\']''').firstMatch(body);
      if (hrefMatch != null) {
        final feedUrl = hrefMatch.group(1)!;
        return SourceMetadata(title: _extractTitle(body, url), originalUrl: url, feedUrl: feedUrl);
      }

      // Fallback: find series page -> navigate to find RSS
      final seriesMatch = RegExp(r'shonenjumpplus\.com/series/\d+').firstMatch(body);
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
""")

# 3. MagapokeAdapter
with open(adapter_dir + "/magapoke_adapter.dart", "w", encoding="utf-8") as f:
    f.write(r"""import 'package:manga_kuru/core/adapters/source_adapter.dart';

class MagapokeAdapter implements SourceAdapter {
  @override
  bool canHandle(String url) => url.contains('pocket.shonenmagazine.com');

  @override
  Future<SourceMetadata?> resolve(String url) async {
    // Extract titleId: /title/{titleId}/episode/{episodeId}
    final match = RegExp(r'title/(\d+)').firstMatch(url);
    if (match == null) return null;

    final titleId = match.group(1)!;
    // RSS URL: https://mgpk-cdn.magazinepocket.com/static/rss/{titleId}/feed.xml
    final feedUrl = 'https://mgpk-cdn.magazinepocket.com/static/rss/$titleId/feed.xml';

    return SourceMetadata(
      title: 'Magapoke $titleId',
      originalUrl: url,
      feedUrl: feedUrl,
    );
  }
}
""")

# 4. SundayWebryAdapter
with open(adapter_dir + "/sunday_webry_adapter.dart", "w", encoding="utf-8") as f:
    f.write(r"""import 'dart:convert';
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
        final feedUrl = 'https://www.sunday-webry.com/rss/series/${_knownSeries[epId]}';
        return SourceMetadata(title: 'Sunday Webry', originalUrl: url, feedUrl: feedUrl);
      }
    }

    // Try HTML fetch to find RSS link
    try {
      final client = HttpClient();
      final request = await client.getUrl(Uri.parse(url));
      request.headers.set('User-Agent', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)');
      final response = await request.close();
      if (response.statusCode != 200) { client.close(); return null; }
      final body = await response.transform(utf8.decoder).join();
      client.close();

      // Pattern 1: <link rel="alternate" type="application/rss+xml" href="...">
      final hrefMatch = RegExp(r'''href=["\']([^"\']*sunday-webry\.com/rss/series/\d+)["\']''').firstMatch(body);
      if (hrefMatch != null) {
        final feedUrl = hrefMatch.group(1)!;
        return SourceMetadata(title: _extractTitle(body, url), originalUrl: url, feedUrl: feedUrl);
      }

      // Pattern 2: direct RSS URL in page
      final rssMatch = RegExp(r'https://www\.sunday-webry\.com/rss/series/\d+').firstMatch(body);
      if (rssMatch != null) {
        return SourceMetadata(title: _extractTitle(body, url), originalUrl: url, feedUrl: rssMatch.group(0)!);
      }
    } catch (_) {}
    return null;
  }

  String _extractTitle(String html, String fallback) {
    final m = RegExp(r'''<title>(.+?)</title>''').firstMatch(html);
    return m != null ? m.group(1)!.trim().replaceAll(' | サンデーうぇぶり', '') : fallback;
  }
}
""")

# 5. SourceResolver
with open(adapter_dir + "/source_resolver.dart", "w", encoding="utf-8") as f:
    f.write(r"""import 'package:manga_kuru/core/adapters/source_adapter.dart';
import 'package:manga_kuru/core/adapters/jump_plus_adapter.dart';
import 'package:manga_kuru/core/adapters/magapoke_adapter.dart';
import 'package:manga_kuru/core/adapters/sunday_webry_adapter.dart';

class UnsupportedUrlException implements Exception {
  final String url;
  UnsupportedUrlException(this.url);
  @override
  String toString() => 'Unsupported URL: $url';
}

class ResolveFailedException implements Exception {
  final String url;
  final String reason;
  ResolveFailedException(this.url, this.reason);
  @override
  String toString() => 'Failed to resolve $url: $reason';
}

class SourceResolver {
  final List<SourceAdapter> _adapters;

  SourceResolver() : _adapters = [
    JumpPlusAdapter(),
    MagapokeAdapter(),
    SundayWebryAdapter(),
  ];

  /// Try each adapter in order. Returns the first successful result.
  Future<SourceMetadata> resolve(String url) async {
    for (final adapter in _adapters) {
      if (adapter.canHandle(url)) {
        final result = await adapter.resolve(url);
        if (result != null) return result;
      }
    }
    throw UnsupportedUrlException(url);
  }

  /// Check if any adapter can handle this URL.
  bool canHandle(String url) {
    return _adapters.any((a) => a.canHandle(url));
  }
}
""")

# 6. Update url_converter.dart to use SourceResolver
with open(base + "/lib/core/url_converter.dart", "w", encoding="utf-8") as f:
    f.write(r"""import 'package:manga_kuru/core/adapters/source_resolver.dart';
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
""")

print("Created all adapter files")

# Verify files
for name in ["source_adapter.dart", "jump_plus_adapter.dart", "magapoke_adapter.dart", "sunday_webry_adapter.dart", "source_resolver.dart", "../url_converter.dart"]:
    path = adapter_dir + "/" + name if not name.startswith("..") else base + "/lib/core/" + name.replace("../", "")
    sz = os.path.getsize(path)
    print(f"  {name}: {sz} bytes")