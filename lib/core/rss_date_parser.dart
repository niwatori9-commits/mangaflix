const _monthMap = {
  "jan": 1, "feb": 2, "mar": 3, "apr": 4, "may": 5, "jun": 6,
  "jul": 7, "aug": 8, "sep": 9, "oct": 10, "nov": 11, "dec": 12,
};

DateTime? parseRssDate(String dateStr) {
  if (dateStr.isEmpty) return null;
  final iso = DateTime.tryParse(dateStr);
  if (iso != null) return iso;
  try {
    var s = dateStr.trim();
    final ci = s.indexOf(",");
    if (ci != -1) s = s.substring(ci + 1).trim();
    final p = s.split(" ");
    if (p.length < 4) return null;
    final day = int.tryParse(p[0]) ?? 1;
    final mon = _monthMap[p[1].toLowerCase()] ?? 1;
    final yr = int.tryParse(p[2]) ?? 2000;
    final tp = p[3].split(":");
    final h = int.tryParse(tp[0]) ?? 0;
    final m = int.tryParse(tp.length > 1 ? tp[1] : "0") ?? 0;
    final sec = int.tryParse(tp.length > 2 ? tp[2] : "0") ?? 0;
    var dt = DateTime(yr, mon, day, h, m, sec);
    if (p.length >= 5) {
      final tz = p[4];
      if (tz.startsWith("+") || tz.startsWith("-")) {
        final sign = tz.startsWith("-") ? -1 : 1;
        final tzp = tz.substring(1).split(":");
        final tzh = int.tryParse(tzp[0]) ?? 0;
        final tzm = int.tryParse(tzp.length > 1 ? tzp[1] : "0") ?? 0;
        dt = dt.add(Duration(hours: sign * tzh, minutes: sign * tzm));
      }
    }
    return dt;
  } catch (_) {
    return null;
  }
}
