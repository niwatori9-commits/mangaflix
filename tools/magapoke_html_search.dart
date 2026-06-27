import "package:http/http.dart" as http;

void main() async {
  final client = http.Client();

  final response = await client.get(
    Uri.parse("https://pocket.shonenmagazine.com/ranking"),
    headers: {"User-Agent": "Mozilla/5.0"},
  );

  final body = response.body;

  // rank numbers
  final rankMatches = RegExp(r"[0-9]+位").allMatches(body);
  print("rank indicators: " + rankMatches.length.toString());

  // all href links
  final hrefMatches = RegExp(r'href="([^"]+)"').allMatches(body);
  final hrefs = hrefMatches.map((m) => m.group(1)!).where((h) => h.startsWith("/") || h.startsWith("https")).toSet().toList();
  print("\nall hrefs (" + hrefs.length.toString() + "):");
  for (final h in hrefs.take(30)) {
    print("  " + h);
  }

  // image alt texts
  final altMatches = RegExp(r'alt="([^"]*)"').allMatches(body);
  final alts = altMatches.map((m) => m.group(1)!).where((a) => a.length > 2).toSet().toList();
  print("\nalt texts (" + alts.length.toString() + "):");
  for (final a in alts.take(30)) {
    print("  " + a);
  }

  client.close();
}
