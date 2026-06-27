import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:manga_kuru/app.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('App launches without error', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: MangaKuruApp()));
    // アプリがエラーなくレンダリングされることを確認
    expect(find.byType(ProviderScope), findsOneWidget);
  });
}
