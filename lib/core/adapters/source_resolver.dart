import 'package:manga_kuru/core/adapters/source_adapter.dart';
import 'package:manga_kuru/core/adapters/jump_plus_adapter.dart';
import 'package:manga_kuru/core/adapters/magapoke_adapter.dart';
import 'package:manga_kuru/core/adapters/sunday_webry_adapter.dart';
import 'package:manga_kuru/core/adapters/comic_days_adapter.dart';
import 'package:manga_kuru/core/adapters/tonari_no_yj_adapter.dart';
import 'package:manga_kuru/core/adapters/kuragebunch_adapter.dart';
import 'package:manga_kuru/core/adapters/giga_viewer_adapter.dart';
import 'package:manga_kuru/core/adapters/kuragebunch_adapter.dart';
import 'package:manga_kuru/core/adapters/giga_viewer_adapter.dart';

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

  SourceResolver()
    : _adapters = [JumpPlusAdapter(), MagapokeAdapter(), SundayWebryAdapter(), ComicDaysAdapter(), TonariNoYjAdapter(),
      KuragebunchAdapter(),
      GigaViewerAdapter(),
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



