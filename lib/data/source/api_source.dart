import 'package:manga_kuru/data/source/update_source.dart';
import 'package:manga_kuru/model/manga.dart';
import 'package:manga_kuru/model/publisher.dart';
import 'package:manga_kuru/model/source_type.dart';

abstract class ApiSourceBase implements UpdateSource {
  @override
  SourceType get type => SourceType.api;

  String get baseUrl;
  Publisher get publisher;

  Future<List<Manga>> fetchFromApi(
      String endpoint,
      Map<String, dynamic> Function(Map<String, dynamic> json) parser);
}
