import "package:manga_kuru/data/source/work_rss_source.dart";
import "package:manga_kuru/model/publisher.dart";

void main() async {
  final sources = [
    WorkRssSource(
      name: "Jump+",
      feedUrl: "https://shonenjumpplus.com/rss",
      publisher: Publisher.shonenJumpPlus,
      rssOrigin: "https://shonenjumpplus.com",
    ),
    WorkRssSource(
      name: "Sunday Webry",
      feedUrl: "https://www.sunday-webry.com/rss",
      publisher: Publisher.sundayWebry,
      rssOrigin: "https://www.sunday-webry.com",
    ),
  ];
  for (final s in sources) {
    print("=== ${s.name} ===");
    final mangas = await s.fetch();
    for (final m in mangas) {
      print("  ${m.title} / ${m.episodeTitle} / ${m.publisher.displayName}");
    }
  }
}
