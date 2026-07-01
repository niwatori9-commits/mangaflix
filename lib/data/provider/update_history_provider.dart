import "dart:convert";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:manga_kuru/model/manga.dart";
import "package:shared_preferences/shared_preferences.dart";

class UpdateHistoryEntry {
  final String mangaId;
  final String title;
  final String? episodeTitle;
  final String? url;
  final String? imageUrl;
  final String publisherName;
  final String? author;
  final DateTime updatedAt;
  final int dayOfWeek; // 1=Mon .. 7=Sun

  const UpdateHistoryEntry({
    required this.mangaId,
    required this.title,
    this.episodeTitle,
    this.url,
    this.imageUrl,
    required this.publisherName,
    this.author,
    required this.updatedAt,
    required this.dayOfWeek,
  });

  Map<String, dynamic> toJson() => {
    "mangaId": mangaId,
    "title": title,
    "episodeTitle": episodeTitle,
    "url": url,
    "imageUrl": imageUrl,
    "publisherName": publisherName,
    "author": author,
    "updatedAt": updatedAt.toIso8601String(),
    "dayOfWeek": dayOfWeek,
  };

  factory UpdateHistoryEntry.fromJson(Map<String, dynamic> json) =>
      UpdateHistoryEntry(
        mangaId: json["mangaId"] as String,
        title: json["title"] as String,
        episodeTitle: json["episodeTitle"] as String?,
        url: json["url"] as String?,
        imageUrl: json["imageUrl"] as String?,
        publisherName: json["publisherName"] as String,
        author: json["author"] as String?,
        updatedAt: DateTime.parse(json["updatedAt"] as String),
        dayOfWeek: json["dayOfWeek"] as int,
      );

  factory UpdateHistoryEntry.fromManga(Manga manga) {
    final dt = manga.latestUpdate ?? DateTime.now();
    return UpdateHistoryEntry(
      mangaId: manga.id,
      title: manga.title,
      episodeTitle: manga.episodeTitle,
      url: manga.url,
      imageUrl: manga.displayImageUrl,
      publisherName: manga.publisher.displayName,
      author: manga.author,
      updatedAt: dt,
      dayOfWeek: dt.weekday,
    );
  }
}

class UpdateHistoryNotifier extends Notifier<List<UpdateHistoryEntry>> {
  static const String _storageKey = "update_history";
  static const int _maxDays = 60;

  @override
  List<UpdateHistoryEntry> build() {
    _load();
    return [];
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_storageKey);
    if (jsonStr == null || jsonStr.isEmpty) {
      state = [];
      return;
    }
    try {
      final list = (jsonDecode(jsonStr) as List).cast<Map<String, dynamic>>();
      state = list.map((e) => UpdateHistoryEntry.fromJson(e)).toList();
    } catch (_) {
      state = [];
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = jsonEncode(state.map((e) => e.toJson()).toList());
    await prefs.setString(_storageKey, jsonStr);
  }

  static String _weekStartKey(DateTime dt) {
    final monday = dt.subtract(Duration(days: dt.weekday - 1));
    return "${monday.year}-${monday.month.toString().padLeft(2, "0")}-${monday.day.toString().padLeft(2, "0")}";
  }

  void recordUpdates(List<Manga> mangas) {
    final now = DateTime.now();
    final cutoff = now.subtract(Duration(days: _maxDays));
    var list = state.where((e) => e.updatedAt.isAfter(cutoff)).toList();
    final keys = list
        .map((e) => "${e.mangaId}_${e.dayOfWeek}_${_weekStartKey(e.updatedAt)}")
        .toSet();
    final added = <UpdateHistoryEntry>[];
    for (final manga in mangas) {
      if (manga.latestUpdate == null) continue;
      final entry = UpdateHistoryEntry.fromManga(manga);
      final k =
          "${entry.mangaId}_${entry.dayOfWeek}_${_weekStartKey(entry.updatedAt)}";
      if (!keys.contains(k)) {
        added.add(entry);
        keys.add(k);
      }
    }
    if (added.isNotEmpty) {
      state = [...list, ...added];
      _save();
    }
  }

  List<UpdateHistoryEntry> byDay(int dayOfWeek) =>
      state.where((e) => e.dayOfWeek == dayOfWeek).toList()
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

  Map<String, List<UpdateHistoryEntry>> groupedByWeek(int dayOfWeek) {
    final byDay = state.where((e) => e.dayOfWeek == dayOfWeek).toList();
    final groups = <String, List<UpdateHistoryEntry>>{};
    for (final e in byDay) {
      final wk = _weekStartKey(e.updatedAt);
      groups.putIfAbsent(wk, () => []).add(e);
    }
    final sorted =
        groups.keys.toList()..sort((a, b) => b.compareTo(a));
    return {for (final k in sorted) k: groups[k]!};
  }

  /// ????????????publisher????????
  Map<String, List<UpdateHistoryEntry>> groupedByPublisher(int dayOfWeek) {
    final byDay = state.where((e) => e.dayOfWeek == dayOfWeek).toList();
    final groups = <String, List<UpdateHistoryEntry>>{};
    for (final e in byDay) {
      groups.putIfAbsent(e.publisherName, () => []).add(e);
    }
    final sorted = groups.keys.toList()..sort();
    return {for (final k in sorted) k: groups[k]!};
  }

  String weekLabel(String weekStartKey) {
    final parts = weekStartKey.split("-");
    if (parts.length != 3) return weekStartKey;
    final d = DateTime(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
    final now = DateTime.now();
    final mon = now.subtract(Duration(days: now.weekday - 1));
    final diff = mon.difference(d).inDays;
    if (diff < 0) return "";
    if (diff == 0) return "今週";
    if (diff == 7) return "先週";
    if (diff == 14) return "2週間前";
    if (diff == 21) return "3週間前";
    return "~ ${weekStartKey}";
  }
}

final updateHistoryProvider =
    NotifierProvider<UpdateHistoryNotifier, List<UpdateHistoryEntry>>(
  () => UpdateHistoryNotifier(),
);
