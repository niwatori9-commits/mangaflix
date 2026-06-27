import 'package:manga_kuru/data/source/rss_source.dart';
import 'package:manga_kuru/model/publisher.dart';

void main() async {
  final sources = [
    RssSource(name: '少年ジャンプ+', feedUrl: 'https://shonenjumpplus.com/rss', publisher: Publisher.shonenJumpPlus),
    RssSource(name: 'サンデーうぇぶり', feedUrl: 'https://www.sunday-webry.com/rss', publisher: Publisher.sundayWebry),
    RssSource(name: 'コミックDAYS', feedUrl: 'https://comic-days.com/rss', publisher: Publisher.comicDays),
    RssSource(name: 'くらげバンチ', feedUrl: 'https://kuragebunch.com/rss', publisher: Publisher.kurageBunch),
  ];

  for (final source in sources) {
    try {
      final mangas = await source.fetch();
      final first = mangas.isNotEmpty ? mangas.first : null;
      if (first != null) {
        print('✅ ${source.name}');
        print('   title: ${first.title}');
        print('   episodeTitle: ${first.episodeTitle}');
        print('   imageUrl: ${first.imageUrl ?? "(なし)"}');
        print('   displayTitle: ${first.displayTitle}');
      } else {
        print('⚠️ ${source.name}: 0件');
      }
    } catch (e) {
      print('❌ ${source.name}: $e');
    }
    print('');
  }
}
