/// RSSの channel.title から作品名を抽出する
///
/// 【ルール】
/// 「出版社名（作品タイトル）」形式 → （ ）内を作品名として採用
/// それ以外 → null（呼び出し元でそのまま使うかfallback）
///
/// 【例】
/// "サンデーうぇぶり（シテの花-能楽師・葉賀琥太朗の咲き方-）" 
///   → "シテの花-能楽師・葉賀琥太朗の咲き方-"
/// "少年ジャンプ＋（夫婦と16歳）" → "夫婦と16歳"
/// "少年ジャンプ＋" → null
String? extractWorkTitleFromChannel(String channelTitle) {
  if (channelTitle.isEmpty) return null;

  // 全角（ ）で囲まれた部分を抽出
  final match = RegExp(r'（(.+?)）').firstMatch(channelTitle);
  if (match != null) {
    final extracted = match.group(1)!.trim();
    if (extracted.isNotEmpty) return extracted;
  }

  // 半角 () 形式にも対応（念のため）
  final matchHalf = RegExp(r'\((.+?)\)').firstMatch(channelTitle);
  if (matchHalf != null) {
    final extracted = matchHalf.group(1)!.trim();
    if (extracted.isNotEmpty) return extracted;
  }

  return null;
}
