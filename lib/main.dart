import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:manga_kuru/app.dart';
import 'package:manga_kuru/core/web_utils.dart';

void main() {
  if (kIsWeb) {
    WebUtils.corsProxyUrl = 'https://api.allorigins.win/raw?url=';
  }
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: MangaKuruApp()));
}
