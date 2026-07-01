import "package:flutter/material.dart";

/// 各セクションタイトル横に表示する「？」ボタン。
/// タップするとそのセクションの説明がポップアップで表示される。
class InfoButton extends StatelessWidget {
  final String title;
  final String message;
  const InfoButton({super.key, required this.title, required this.message});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: const Color(0xFF1E1E1E),
          title: Text(title, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)),
          content: Text(message, style: const TextStyle(color: Colors.grey, fontSize: 12, height: 1.5)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text("OK", style: TextStyle(color: Color(0xFFE50914), fontSize: 12, fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.only(left: 4),
        child: Icon(Icons.help_outline, color: Colors.grey.shade500, size: 16),
      ),
    );
  }
}
