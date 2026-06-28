class Source {
  final String id;
  final String url;
  final String title;
  final String feedUrl;
  final bool enabled;
  final bool isBuiltin;
  final DateTime addedAt;

  const Source({
    required this.id,
    required this.url,
    required this.title,
    required this.feedUrl,
    this.enabled = true,
    this.isBuiltin = false,
    required this.addedAt,
  });

  Source copyWith({bool? enabled, String? title, String? feedUrl}) => Source(
    id: id,
    url: url,
    title: title ?? this.title,
    feedUrl: feedUrl ?? this.feedUrl,
    enabled: enabled ?? this.enabled,
    isBuiltin: isBuiltin,
    addedAt: addedAt,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'url': url,
    'title': title,
    'feedUrl': feedUrl,
    'enabled': enabled,
    'addedAt': addedAt.toIso8601String(),
  };

  factory Source.fromJson(Map<String, dynamic> json) => Source(
    id: json['id'] as String,
    url: json['url'] as String,
    title: json['title'] as String,
    feedUrl: json['feedUrl'] as String,
    enabled: json['enabled'] as bool? ?? true,
    isBuiltin: json['isBuiltin'] as bool? ?? false,
    addedAt: DateTime.parse(json['addedAt'] as String),
  );
}
