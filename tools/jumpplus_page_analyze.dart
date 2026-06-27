import "package:http/http.dart" as http;

void main() async {
  final client = http.Client();
  final url = "https://shonenjumpplus.com/episode/9253191254640655759";
  final response = await client.get(Uri.parse(url), headers: {"User-Agent": "Mozilla/5.0"});
  final body = response.body;

  // JSONっぽい部分からseries_idを探す
  final matches = RegExp(r"series_id[^,}]+").allMatches(body);
  print("series_id candidates:");
  for (final m in matches.take(5)) {
    print("  " + m.group(0)!);
  }

  // data-系の属性を探す
  final dataMatches = RegExp(r"data-[a-z-]+=""[^""]+""").allMatches(body);
  print("\ndata attributes containing 'series':");
  for (final m in dataMatches) {
    if (m.group(0)!.contains("series")) {
      print("  " + m.group(0)!);
    }
  }

  // __NEXT_DATA__ や __INITIAL_STATE__ があれば
  for (final pattern in [
    r"__NEXT_DATA__",
    r"__INITIAL_STATE__",
    r"__NUXT__",
    r"__PRELOADED_STATE__",
  ]) {
    if (body.contains(pattern)) {
      print("\nfound: " + pattern);
      final match = RegExp(pattern + r"[\s\S]{0,200}").firstMatch(body);
      if (match != null) print("  context: " + match.group(0)!);
    }
  }

  // rss/series を含むURL
  final rssUrlMatches = RegExp(r"rss/series/[^""]+").allMatches(body);
  print("\nrss/series URLs:");
  for (final m in rssUrlMatches) {
    print("  " + m.group(0)!);
  }

  client.close();
}
