enum Publisher {
  // === 集英社 ===
  shonenJumpPlus("少年ジャンプ＋", "https://shonenjumpplus.com"),
  tonariNoYj("となりのヤングジャンプ", "https://tonarinoyj.jp"),

  // === 講談社 ===
  comicDays("コミックDAYS", "https://comic-days.com"),
  andSofa("＆Sofa", "https://andsofa.com"),
  morningTwo("モーニング・ツー", "https://morning-two.com"),
  tsukiMagaKichi("月マガ基地", "https://comic.manga-magazine.com"),
  bibliosirius("ビブリオシリウス", "https://bibliosirius.kodansha.co.jp"),

  // === 新潮社 ===
  kuragebunch("くらげバンチ", "https://kuragebunch.com"),
  comicBunchKai("コミックバンチKai", "https://comicbunch-kai.com"),
  kujirabunch("くじらバンチ", "https://kujirabunch.com"),

  // === ヒーローズ ===
  herosWeb("HERO\u2019S Web", "https://heros-web.com"),

  // === リイド社 ===
  comicBorder("コミックボーダー", "https://comicborder.com"),

  // === オーバーラップ ===
  comicGardo("コミックガルド", "https://comic-gardo.com"),
  comicGardoPlus("コミックガルド＋", "https://comic-gardo-plus.com"),

  // === コアミックス ===
  comicZenon("ゼノン編集部", "https://comic-zenon.com"),

  // === マッグガーデン ===
  magcomi("マグコミ", "https://magcomi.com"),

  // === 双葉社 ===
  webAction("webアクション", "https://comic-action.com"),

  // === 芳文社 ===
  comicTrail("コミックトレイル", "https://comic-trail.com"),
  mangaTimeSquare("まんがタイムSquare", "https://manga-time-square.com"),

  // === 祥伝社 ===
  feelWeb("FEEL web", "https://feelweb.jp"),

  // === 小学館 ===
  sundayWebry("サンデーうぇぶり", "https://www.sunday-webry.com"),

  // === ホーム社 ===
  ogyaaa("COMIC OGYAAA!!", "https://ogyaaa.com"),

  // === アース・スター ===
  comicEarthstar("コミック アース・スター", "https://comic-earthstar.com"),

  // === シュークリーム ===
  ourFeel("OUR FEEL", "https://ourfeel.jp"),

  // === 文藝春秋 ===
  comicSeasons("Seasons", "https://comic-seasons.com"),

  // === 一迅社 ===
  ichicomi("一迅プラス", "https://ichicomi.com"),

  // === 少年画報社 ===
  comicYours("COMIC Y-OURS", "https://comic-yours.com"),

  // === その他 ===
  magaPoke("マガポケ", "https://pocket.shonenmagazine.com"),
  custom("\u30de\u30a4RSS", "");

  final String displayName;
  final String baseUrl;

  const Publisher(this.displayName, this.baseUrl);
}


