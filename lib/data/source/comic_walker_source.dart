import "dart:convert";
import "package:http/http.dart" as http;
import "package:html/parser.dart" as parser;
import "package:manga_kuru/data/source/update_source.dart";
import "package:manga_kuru/model/manga.dart";
import "package:manga_kuru/model/publisher.dart";
import "package:manga_kuru/model/source_type.dart";
import "package:manga_kuru/model/update_status.dart";

/// JhR~iR~bNEH[J[jpSource
///
/// comic-walker.com Next.jsRSS񋟂ĂȂB
/// LOy[W __NEXT_DATA__ i擾B
///
/// t[:
///   1. LOy[W __NEXT_DATA__ iꗗ擾
///   2. eȉڍ׃y[W __NEXT_DATA__ ŐVGs\[h擾
class ComicWalkerSource implements UpdateSource {
  @override
  SourceType get type => SourceType.html;
  @override
  String get name => "JhR~";
  final http.Client _client;

  ComicWalkerSource({http.Client? client}) : _client = client ?? http.Client();

  @override
  Future<List<Manga>> fetch() async {
    try {
      // LOy[Wiꗗ擾
      final works = await _fetchRankingWorks();
      if (works.isEmpty) return [];

      final mangas = <Manga>[];
      for (final work in works.take(10)) {
        final manga = await _fetchWorkDetail(work);
        if (manga != null) mangas.add(manga);
      }
      return mangas;
    } catch (_) {
      return [];
    }
  }

  /// LOy[W __NEXT_DATA__ iꗗ𒊏o
  Future<List<_WorkInfo>> _fetchRankingWorks() async {
    try {
      final response = await _client
          .get(
            Uri.parse("https://comic-walker.com/ranking"),
            headers: {"User-Agent": "MangaKuru/1.0"},
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) return [];

      final nextData = _extractNextData(response.body);
      if (nextData == null) return [];

      final works = <_WorkInfo>[];
      final seen = <String>{};

      // __NEXT_DATA__  work objects 𒊏o
      // "workCode":"KC_..." ̃p^[
      for (final m in RegExp(r'"workCode":"([^"]+)"').allMatches(nextData)) {
        final code = m.group(1)!;
        if (seen.contains(code)) continue;
        seen.add(code);

        String? title;
        final titleMatch = RegExp(r'"title":"([^"]+)"').allMatches(nextData);
        // workCodeɑΉtitle͕ʓr擾
        works.add(_WorkInfo(workCode: code));
      }

      return works.take(30).toList();
    } catch (_) {
      return [];
    }
  }

  /// iڍ׃y[WŐVGs\[h擾
  Future<Manga?> _fetchWorkDetail(_WorkInfo work) async {
    try {
      final url = "https://comic-walker.com/detail/${work.workCode}";
      final response = await _client
          .get(
            Uri.parse(url),
            headers: {"User-Agent": "MangaKuru/1.0"},
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) return null;

      final nextData = _extractNextData(response.body);
      if (nextData == null) return null;

      // i
      final title = _extractJsonString(nextData, "title");
      if (title == null || title.isEmpty) return null;

      // TlC
      String? thumbnail;
      final thumbMatch = RegExp(r'"thumbnail":"([^"]+)"').firstMatch(nextData);
      if (thumbMatch != null) {
        thumbnail = thumbMatch.group(1)!.replaceAll(r'\u0026', '&');
      }

      // og:imagẽtH[obN
      if (thumbnail == null) {
        final ogMatch = RegExp(r'og:image[^"]+" content="([^"]+)"').firstMatch(response.body);
        if (ogMatch != null) thumbnail = ogMatch.group(1)!;
      }

      // 
      String? author;
      final authorMatch = RegExp(r'"authors":\[[^\]]*"name":"([^"]+)"').firstMatch(nextData);
      if (authorMatch != null) {
        author = authorMatch.group(1)!;
      }

      // ŐVGs\[h̃N
      String? latestEpisodeUrl;
      // __NEXT_DATA__ŐVGs\[hR[hT
      final episodeMatch = RegExp(r'"episodeCode":"([^"]+)"').firstMatch(nextData);
      if (episodeMatch != null) {
        latestEpisodeUrl = "https://comic-walker.com/detail/${work.workCode}/episodes/${episodeMatch.group(1)}";
      }

      return Manga(
        id: work.workCode,
        title: title,
        author: author ?? "",
        publisher: Publisher.kadoComi,
        url: latestEpisodeUrl ?? url,
        imageUrl: thumbnail,
        latestUpdate: DateTime.now(),
        updateStatus: UpdateStatus.updated,
      );
    } catch (_) {
      return null;
    }
  }

  /// HTML __NEXT_DATA__ JSON𒊏o
  String? _extractNextData(String html) {
    final match = RegExp(r'__NEXT_DATA__[^>]*>(.*?)</script>', dotAll: true).firstMatch(html);
    return match?.group(1);
  }

  /// JSON񂩂L[̒l𒊏oiVvRegexx[Xj
  String? _extractJsonString(String json, String key) {
    final match = RegExp('"$key":"([^"\\\\]*(?:\\\\.[^"\\\\]*)*)"').firstMatch(json);
    if (match == null) return null;
    return match.group(1)!.replaceAll(r'\u0026', '&').replaceAll(r'\/', '/');
  }
}

class _WorkInfo {
  final String workCode;
  const _WorkInfo({required this.workCode});
}
