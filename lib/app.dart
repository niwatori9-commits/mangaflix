import 'package:flutter/material.dart';
import 'package:manga_kuru/ui/pages/home_page.dart';

class MangaKuruApp extends StatelessWidget {
  const MangaKuruApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
        textTheme: const TextTheme(
          displayLarge: TextStyle(fontFamilyFallback: ['Yu Gothic', 'Meiryo']),
          displayMedium: TextStyle(fontFamilyFallback: ['Yu Gothic', 'Meiryo']),
          displaySmall: TextStyle(fontFamilyFallback: ['Yu Gothic', 'Meiryo']),
          headlineLarge: TextStyle(fontFamilyFallback: ['Yu Gothic', 'Meiryo']),
          headlineMedium: TextStyle(fontFamilyFallback: ['Yu Gothic', 'Meiryo']),
          headlineSmall: TextStyle(fontFamilyFallback: ['Yu Gothic', 'Meiryo']),
          titleLarge: TextStyle(fontFamilyFallback: ['Yu Gothic', 'Meiryo']),
          titleMedium: TextStyle(fontFamilyFallback: ['Yu Gothic', 'Meiryo']),
          titleSmall: TextStyle(fontFamilyFallback: ['Yu Gothic', 'Meiryo']),
          bodyLarge: TextStyle(fontFamilyFallback: ['Yu Gothic', 'Meiryo']),
          bodyMedium: TextStyle(fontFamilyFallback: ['Yu Gothic', 'Meiryo']),
          bodySmall: TextStyle(fontFamilyFallback: ['Yu Gothic', 'Meiryo']),
          labelLarge: TextStyle(fontFamilyFallback: ['Yu Gothic', 'Meiryo']),
          labelMedium: TextStyle(fontFamilyFallback: ['Yu Gothic', 'Meiryo']),
          labelSmall: TextStyle(fontFamilyFallback: ['Yu Gothic', 'Meiryo']),
        ),
      ),
      home: const HomePage(),
    );
  }
}
