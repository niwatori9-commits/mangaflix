import 'package:flutter/material.dart';
import 'package:manga_kuru/ui/pages/home_page.dart';

class MangaKuruApp extends StatelessWidget {
  const MangaKuruApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '漫画巡回',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}
