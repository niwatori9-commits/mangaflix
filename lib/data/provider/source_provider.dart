import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:manga_kuru/model/source.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SourcesNotifier extends Notifier<List<Source>> {
  static const String _storageKey = 'sources_v2';

  @override
  List<Source> build() {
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
      state = list.map((e) => Source.fromJson(e)).toList();
    } catch (_) {
      state = [];
    }
  }

  Future<void> add(String url, String feedUrl, String title) async {
    final source = Source(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      url: url,
      title: title,
      feedUrl: feedUrl,
      enabled: true,
      addedAt: DateTime.now(),
    );
    state = [...state, source];
    await _save();
  }

  Future<void> toggle(String id) async {
    state = state
        .map((s) => s.id == id ? s.copyWith(enabled: !s.enabled) : s)
        .toList();
    await _save();
  }

  Future<void> remove(String id) async {
    state = state.where((s) => s.id != id).toList();
    await _save();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = jsonEncode(state.map((s) => s.toJson()).toList());
    await prefs.setString(_storageKey, jsonStr);
  }
}

final sourcesProvider = NotifierProvider<SourcesNotifier, List<Source>>(
  () => SourcesNotifier(),
);

final enabledSourcesProvider = Provider<List<Source>>((ref) {
  return ref.watch(sourcesProvider).where((s) => s.enabled).toList();
});
