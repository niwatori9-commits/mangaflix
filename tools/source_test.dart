import 'package:manga_kuru/data/source/rss_source.dart';
import 'package:manga_kuru/model/publisher.dart';

void main() async {
  final sources = [
    RssSource(name: 'マガポケ', feedUrl: 'https://pocket.shonenmagazine.com/article/feed', publisher: Publisher.magaPoke),
    RssSource(name: '少年ジャンプ+', feedUrl: 'https://shonenjumpplus.com/rss', publisher: Publisher.shonenJumpPlus),
    RssSource(name: 'サンデーうぇぶり', feedUrl: 'https://www.sunday-webry.com/rss', publisher: Publisher.sundayWebry),
    RssSource(name: 'コミックDAYS', feedUrl: 'https://comic-days.com/rss', publisher: Publisher.comicDays),
    RssSource(name: 'くらげバンチ', feedUrl: 'https://kuragebunch.com/rss', publisher: Publisher.kurageBunch),
  ];

  for (final source in sources) {
    try {
      final mangas = await source.fetch();
      final manga = mangas.isNotEmpty ? mangas.first.title : '(なし)';
      print('✅ ${source.name}: ${mangas.length}件 (例: $manga)');
    } catch (e) {
      print('❌ ${source.name}: $e');
    }
  }
}
