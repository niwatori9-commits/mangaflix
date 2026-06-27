import 'package:manga_kuru/model/manga.dart';
import 'package:manga_kuru/model/source_type.dart';

abstract class UpdateSource {
  SourceType get type;
  String get name;
  Future<List<Manga>> fetch();
}
