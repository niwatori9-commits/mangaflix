import "package:flutter/material.dart";
import "package:shared_preferences/shared_preferences.dart";

class FirstTimeHelper {
  static const String _prefix = "first_time_";
  static final Set<String> _shown = {};

  static Future<bool> _shouldShow(String id) async {
    if (_shown.contains(id)) return false;
    final prefs = await SharedPreferences.getInstance();
    return !(prefs.getBool("$_prefix$id") ?? false);
  }

  static Future<void> _markShown(String id) async {
    _shown.add(id);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool("$_prefix$id", true);
  }

  static Future<bool> showOnce(
    BuildContext context,
    String id,
    IconData icon,
    String title,
    String message,
  ) async {
    if (!await _shouldShow(id)) return false;
    if (!context.mounted) return false;
    await showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.6),
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
        buttonPadding: EdgeInsets.zero,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFFE50914).withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 24, color: const Color(0xFFE50914)),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700, letterSpacing: 0.5),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              style: TextStyle(color: Colors.grey.shade400, fontSize: 13, height: 1.6),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
          ],
        ),
        actions: [
          Center(
            child: SizedBox(
              width: 160,
              height: 40,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE50914),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                  elevation: 0,
                ),
                onPressed: () { Navigator.pop(ctx); _markShown(id); },
                child: const Text("‚í‚©‚Á‚½", style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: 1)),
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
    return true;
  }

  static Future<void> resetAll() async {
    _shown.clear();
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys().where((k) => k.startsWith(_prefix));
    for (final k in keys) {
      await prefs.remove(k);
    }
  }
}
