import 'package:http/http.dart' as http;

/// OGP (Open Graph Protocol) 情報
class OgpInfo {
  final String? title;
  final String? imageUrl;
  final String? description;

  const OgpInfo({this.title, this.imageUrl, this.description});
}

/// 作品ページのHTMLからOGP情報を取得する
///
/// 初回お気に入り登録時にのみ呼ばれる。結果はローカル保存される。
class OgpFetcher {
  final http.Client _client;

  OgpFetcher({http.Client? client}) : _client = client ?? http.Client();

  Future<OgpInfo> fetch(String url) async {
    try {
      final response = await _client
          .get(
            Uri.parse(url),
            headers: {'User-Agent': 'MangaKuru/1.0'},
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) {
        return const OgpInfo();
      }

      return _parseOgp(response.body);
    } catch (_) {
      return const OgpInfo();
    }
  }

  OgpInfo _parseOgp(String html) {
    String? title;
    String? imageUrl;
    String? description;

    // <meta property="og:title" content="...">
    final titleMatch = RegExp(
      r'<meta\s+(?:property|name)="(?:og:)?title"[^>]+content="([^"]*)"',
      caseSensitive: false,
    ).firstMatch(html);
    if (titleMatch != null) {
      title = _decodeHtmlEntities(titleMatch.group(1)!);
    }

    // <meta property="og:image" content="...">
    final imageMatch = RegExp(
      r'<meta\s+(?:property|name)="(?:og:)?image"[^>]+content="([^"]*)"',
      caseSensitive: false,
    ).firstMatch(html);
    if (imageMatch != null) {
      imageUrl = imageMatch.group(1)!;
      // 相対パスの場合は絶対パスに変換（簡易）
      if (imageUrl.startsWith('//')) {
        imageUrl = 'https:$imageUrl';
      }
    }

    // <meta property="og:description" content="...">
    final descMatch = RegExp(
      r'<meta\s+(?:property|name)="(?:og:)?description"[^>]+content="([^"]*)"',
      caseSensitive: false,
    ).firstMatch(html);
    if (descMatch != null) {
      description = _decodeHtmlEntities(descMatch.group(1)!);
    }

    // フォールバック: <title>タグ
    if (title == null) {
      final htmlTitleMatch =
          RegExp(r'<title>([^<]*)</title>', caseSensitive: false).firstMatch(html);
      if (htmlTitleMatch != null) {
        title = _decodeHtmlEntities(htmlTitleMatch.group(1)!);
      }
    }

    return OgpInfo(title: title, imageUrl: imageUrl, description: description);
  }

  String _decodeHtmlEntities(String text) {
    return text
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&#x27;', "'")
        .replaceAll('&#x2F;', '/');
  }
}
