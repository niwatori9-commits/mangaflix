import "package:manga_kuru/core/rss_title_extractor.dart";

/// RSSのitem.titleから作品名を軽量推測する
/// 出版社統合RSSではitem.titleに「話数 + 作品名」のパターンがある
///
/// 【対応パターン】
/// パターン1: [第XX話]作品名（ジャンプ+）
///   例: "[第4歩目]あっ、悪魔ちゃん" -> "あっ、悪魔ちゃん"
///
/// 【注意】
/// - item.titleからの推測はあくまで補助
/// - お気に入り登録時のOGP取得で正しい作品名に上書きされる
/// - 推測できない場合はnullを返す（呼び出し元でchannel.title等を使用）
String? guessWorkTitleFromItem(String itemTitle) {
  if (itemTitle.isEmpty) return null;

  // パターン1: "[第XX話]作品名" 形式（ジャンプ+）
  // "[第4歩目]あっ、悪魔ちゃん" -> "あっ、悪魔ちゃん"
  var match = RegExp(r"^\[.+?\]\s*(.+)$").firstMatch(itemTitle);
  if (match != null) {
    final name = match.group(1)!.trim();
    if (name.isNotEmpty && name.length > 1) return name;
  }

  // パターン2: "第XX話" で始まる場合の除去
  // "第８９話　逃走" -> 誤爆しやすいので除外
  // 代わりに「第XX話」より後ろが短すぎる場合は作品名とみなさない

  return null;
}
