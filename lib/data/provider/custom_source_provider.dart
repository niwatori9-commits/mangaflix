import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CustomSource {
  final String id;
  final String title;
  final String url;
  final DateTime addedAt;
  const CustomSource({
    required this.id,
    required this.title,
    required this.url,
    required this.addedAt,
  });
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'url': url,
    'addedAt': addedAt.toIso8601String(),
  };
  factory CustomSource.fromJson(Map<String, dynamic> json) => CustomSource(
    id: json['id'] as String,
    title: json['title'] as String,
    url: json['url'] as String,
    addedAt: DateTime.parse(json['addedAt'] as String),
  );
}

class CustomSourcesNotifier extends Notifier<List<CustomSource>> {
  @override
  List<CustomSource> build() {
    _load();
    return [];
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString('custom_sources');
    if (jsonStr == null || jsonStr.isEmpty) {
      state = [];
      return;
    }
    final list = (jsonDecode(jsonStr) as List).cast<Map<String, dynamic>>();
    state = list.map((e) => CustomSource.fromJson(e)).toList();
  }

  Future<void> add(String title, String url) async {
    final source = CustomSource(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      url: url,
      addedAt: DateTime.now(),
    );
    state = [...state, source];
    await _save();
  }

  Future<void> remove(String id) async {
    state = state.where((s) => s.id != id).toList();
    await _save();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = jsonEncode(state.map((s) => s.toJson()).toList());
    await prefs.setString('custom_sources', jsonStr);
  }
}

final customSourcesProvider =
    NotifierProvider<CustomSourcesNotifier, List<CustomSource>>(
      () => CustomSourcesNotifier(),
    );
