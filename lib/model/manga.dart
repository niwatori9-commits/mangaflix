import 'package:manga_kuru/model/publisher.dart';
import 'package:manga_kuru/model/update_status.dart';

class Manga {
  final String id;
  final String title;
  final String? episodeTitle;
  final String author;
  final Publisher publisher;
  final String? url;
  final String? imageUrl;
  final String? ogImageUrl;
  final String? normalizedTitle;
  final DateTime? latestUpdate;
  final UpdateStatus updateStatus;

  const Manga({
    required this.id,
    required this.title,
    this.episodeTitle,
    this.author = '',
    required this.publisher,
    this.url,
    this.imageUrl,
    this.ogImageUrl,
    this.normalizedTitle,
    this.latestUpdate,
    this.updateStatus = UpdateStatus.unknown,
  });

  Manga copyWith({
    String? id,
    String? title,
    String? episodeTitle,
    String? author,
    Publisher? publisher,
    String? url,
    String? imageUrl,
    String? ogImageUrl,
    String? normalizedTitle,
    DateTime? latestUpdate,
    UpdateStatus? updateStatus,
  }) {
    return Manga(
      id: id ?? this.id,
      title: title ?? this.title,
      episodeTitle: episodeTitle ?? this.episodeTitle,
      author: author ?? this.author,
      publisher: publisher ?? this.publisher,
      url: url ?? this.url,
      imageUrl: imageUrl ?? this.imageUrl,
      ogImageUrl: ogImageUrl ?? this.ogImageUrl,
      normalizedTitle: normalizedTitle ?? this.normalizedTitle,
      latestUpdate: latestUpdate ?? this.latestUpdate,
      updateStatus: updateStatus ?? this.updateStatus,
    );
  }

  /// \p^Cg: normalizedTitle > title
  String get displayTitle => normalizedTitle ?? title;

  /// \p摜URL: ogImageUrl > imageUrl > null
  String? get displayImageUrl => ogImageUrl ?? imageUrl;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'episodeTitle': episodeTitle,
    'author': author,
    'publisher': publisher.name,
    'url': url,
    'imageUrl': imageUrl,
    'ogImageUrl': ogImageUrl,
    'normalizedTitle': normalizedTitle,
    'latestUpdate': latestUpdate?.toIso8601String(),
  };

  factory Manga.fromJson(Map<String, dynamic> json) => Manga(
    id: json['id'] as String,
    title: json['title'] as String,
    episodeTitle: json['episodeTitle'] as String?,
    author: json['author'] as String? ?? '',
    publisher: Publisher.values.firstWhere(
      (p) => p.name == json['publisher'],
    ),
    url: json['url'] as String?,
    imageUrl: json['imageUrl'] as String?,
    ogImageUrl: json['ogImageUrl'] as String?,
    normalizedTitle: json['normalizedTitle'] as String?,
    latestUpdate: json['latestUpdate'] != null
        ? DateTime.parse(json['latestUpdate'] as String)
        : null,
  );
}
