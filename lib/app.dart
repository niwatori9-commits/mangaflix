import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:manga_kuru/data/provider/settings_provider.dart";
import "package:manga_kuru/data/provider/onboarding_provider.dart";
import "package:manga_kuru/ui/pages/home_page.dart";
import "package:manga_kuru/ui/pages/onboarding_page.dart";

class MangaKuruApp extends ConsumerWidget {
  const MangaKuruApp({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDarkMode = ref.watch(settingsProvider.select((s) => s.isDarkMode));
    return MaterialApp(
      title: "",
      debugShowCheckedModeBanner: false,
      theme: _buildTheme(Brightness.light),
      darkTheme: _buildTheme(Brightness.dark),
      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: _HomeRouter(),
    );
  }

  ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return ThemeData(
      colorSchemeSeed: Colors.red,
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: isDark
          ? const Color(0xFF141414)
          : const Color(0xFFF5F5F5),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: isDark ? Colors.white : Colors.black,
      ),
      cardTheme: CardThemeData(
        color: isDark ? const Color(0xFF1E1E1E) : const Color(0xFFFFFFFF),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(fontFamilyFallback: ["Yu Gothic", "Meiryo"]),
        displayMedium: TextStyle(fontFamilyFallback: ["Yu Gothic", "Meiryo"]),
        displaySmall: TextStyle(fontFamilyFallback: ["Yu Gothic", "Meiryo"]),
        headlineLarge: TextStyle(fontFamilyFallback: ["Yu Gothic", "Meiryo"]),
        headlineMedium: TextStyle(fontFamilyFallback: ["Yu Gothic", "Meiryo"]),
        headlineSmall: TextStyle(fontFamilyFallback: ["Yu Gothic", "Meiryo"]),
        titleLarge: TextStyle(fontFamilyFallback: ["Yu Gothic", "Meiryo"]),
        titleMedium: TextStyle(fontFamilyFallback: ["Yu Gothic", "Meiryo"]),
        titleSmall: TextStyle(fontFamilyFallback: ["Yu Gothic", "Meiryo"]),
        bodyLarge: TextStyle(fontFamilyFallback: ["Yu Gothic", "Meiryo"]),
        bodyMedium: TextStyle(fontFamilyFallback: ["Yu Gothic", "Meiryo"]),
        bodySmall: TextStyle(fontFamilyFallback: ["Yu Gothic", "Meiryo"]),
        labelLarge: TextStyle(fontFamilyFallback: ["Yu Gothic", "Meiryo"]),
        labelMedium: TextStyle(fontFamilyFallback: ["Yu Gothic", "Meiryo"]),
        labelSmall: TextStyle(fontFamilyFallback: ["Yu Gothic", "Meiryo"]),
      ),
    );
  }
}

class _HomeRouter extends ConsumerWidget {
  const _HomeRouter();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final onboardingAsync = ref.watch(onboardingCompletedProvider);
    return onboardingAsync.when(
      data: (completed) =>
          completed ? const HomePage() : const OnboardingPage(),
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (_, __) => const HomePage(),
    );
  }
}
