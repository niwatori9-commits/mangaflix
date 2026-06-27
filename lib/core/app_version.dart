/// Centralized app version management.
/// Update this file on every release.
class AppVersion {
  static const String version = '1.1.1';
  static const String buildDate = '2026-06-28';
  static const String buildLabel = 'v1.1.1 (2026-06-28)';

  static const List<ChangelogEntry> changelog = [
    ChangelogEntry('1.1.1', '2026-06-28', ['Fix: Comic Days RSS bug (missing seriesId in URL)', 'Add: Version display in Settings', 'Add: Version footer on home page']),
    ChangelogEntry('1.1.0', '2026-06-28', ['Symbol-based navigation (icons only)', 'Settings page with publisher toggle', 'Version display', 'Git backup initialized']),
    ChangelogEntry('1.0.0', '2026-06-27', ['Initial release', 'RSS fetch from Magapoke, Jump+, Sunday Webry, Comic Days, Kurage Bunch, Comic Walker', 'Netflix-style card UI', 'Hero banner', 'Favorites management']),
  ];
}

class ChangelogEntry {
  final String version;
  final String date;
  final List<String> changes;
  const ChangelogEntry(this.version, this.date, this.changes);
}
