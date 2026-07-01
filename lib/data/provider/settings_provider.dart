import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:manga_kuru/model/publisher.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettings {
  final List<Publisher> enabledPublishers;
  final bool isDarkMode;
  final bool publisherSourcesEnabled;
  final bool customSourcesEnabled;
  const AppSettings({
    this.enabledPublishers = const [],
    this.isDarkMode = true,
    this.publisherSourcesEnabled = true,
    this.customSourcesEnabled = true,
  });
  AppSettings copyWith({
    List<Publisher>? enabledPublishers,
    bool? isDarkMode,
    bool? publisherSourcesEnabled,
    bool? customSourcesEnabled,
  }) => AppSettings(
    enabledPublishers: enabledPublishers ?? this.enabledPublishers,
    isDarkMode: isDarkMode ?? this.isDarkMode,
    publisherSourcesEnabled: publisherSourcesEnabled ?? this.publisherSourcesEnabled,
    customSourcesEnabled: customSourcesEnabled ?? this.customSourcesEnabled,
  );
}

class SettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() {
    _load();
    return AppSettings(enabledPublishers: Publisher.values.toList(), isDarkMode: true, publisherSourcesEnabled: true, customSourcesEnabled: true);
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final json = prefs.getString('settings_enabled_publishers');
    final darkMode = prefs.getBool('settings_dark_mode') ?? true;
    if (json == null || json.isEmpty) {
      // First run: enable all
      state = AppSettings(
        enabledPublishers: Publisher.values.toList(),
        isDarkMode: darkMode,
        publisherSourcesEnabled: true,
        customSourcesEnabled: true,
      );
      return;
    }
    final list = (jsonDecode(json) as List).cast<String>();
    state = AppSettings(
      enabledPublishers: list
          .map((n) => Publisher.values.where((p) => p.name == n).firstOrNull)
          .whereType<Publisher>()
          .toList(),
      isDarkMode: darkMode,
      publisherSourcesEnabled: prefs.getBool('settings_publisher_sources') ?? true,
      customSourcesEnabled: prefs.getBool('settings_custom_sources') ?? true,
    );
  }

  Future<void> setEnabledPublishers(List<Publisher> publishers) async {
    state = state.copyWith(enabledPublishers: publishers, publisherSourcesEnabled: true);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'settings_enabled_publishers',
      jsonEncode(publishers.map((p) => p.name).toList()),
    );
  }

  Future<void> toggleDarkMode() async {
    final newValue = !state.isDarkMode;
    state = state.copyWith(isDarkMode: newValue);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('settings_dark_mode', newValue);
  }

  Future<void> togglePublisher(Publisher p) async {
    final list = List<Publisher>.from(state.enabledPublishers);
    if (list.contains(p)) {
      list.remove(p);
    } else {
      list.add(p);
    }
    // Auto-enable master when toggling individual
    state = state.copyWith(enabledPublishers: list, publisherSourcesEnabled: true);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'settings_enabled_publishers',
      jsonEncode(list.map((p) => p.name).toList()),
    );
  }

  Future<void> togglePublisherSourcesMaster(bool enabled) async {
    state = state.copyWith(publisherSourcesEnabled: enabled);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('settings_publisher_sources', enabled);
  }

  Future<void> toggleCustomSourcesMaster(bool enabled) async {
    state = state.copyWith(customSourcesEnabled: enabled);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('settings_custom_sources', enabled);
  }

  Future<void> clearCache() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    state = const AppSettings(enabledPublishers: [], publisherSourcesEnabled: true, customSourcesEnabled: true);
    await _load();
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(
  () => SettingsNotifier(),
);
