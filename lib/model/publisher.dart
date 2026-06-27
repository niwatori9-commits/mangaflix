enum Publisher {
  shonenJumpPlus('少年ジャンプ+', 'https://shonenjumpplus.com'),
  magaPoke('マガポケ', 'https://pocket.shonenmagazine.com'),
  sundayWebry('サンデーうぇぶり', 'https://www.sunday-webry.com'),
  mangaOne('マンガワン', 'https://manga-one.com'),
  yanmagaWeb('ヤンマガWeb', 'https://yanmaga.jp'),
  comicDays('コミックDAYS', 'https://comic-days.com'),
  ganma('GANMA!', 'https://ganma.jp'),
  kadoComi('カドコミ', 'https://kadocomi.com'),
  kurageBunch('くらげバンチ', 'https://kuragebunch.com'),
  mangaCross('マンガクロス', 'https://manga-cross.com');

  final String displayName;
  final String baseUrl;

  const Publisher(this.displayName, this.baseUrl);
}
