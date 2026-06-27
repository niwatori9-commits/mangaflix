import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:manga_kuru/model/publisher.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettings {
  final List<Publisher> enabledPublishers;
  const AppSettings({this.enabledPublishers = const []});
  AppSettings copyWith({List<Publisher>? enabledPublishers}) =>
    AppSettings(enabledPublishers: enabledPublishers ?? this.enabledPublishers);
}

class SettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() {
    _load();
    return const AppSettings(enabledPublishers: []);
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final json = prefs.getString('settings_enabled_publishers');
    if (json == null) {
      // First run: enable all
      state = AppSettings(enabledPublishers: Publisher.values.toList());
      return;
    }
    final list = (jsonDecode(json) as List).cast<String>();
    state = AppSettings(
      enabledPublishers: list
        .map((n) => Publisher.values.where((p) => p.name == n).firstOrNull)
        .whereType<Publisher>()
        .toList(),
    );
  }

  Future<void> togglePublisher(Publisher p) async {
    final list = List<Publisher>.from(state.enabledPublishers);
    if (list.contains(p)) {
      list.remove(p);
    } else {
      list.add(p);
    }
    state = state.copyWith(enabledPublishers: list);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('settings_enabled_publishers', jsonEncode(list.map((p) => p.name).toList()));
  }

  Future<void> clearCache() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    state = const AppSettings(enabledPublishers: []);
    await _load();
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(
  () => SettingsNotifier(),
);
