import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_berita/auth.dart';
import 'package:project_berita/ui.dart';

void main() {
  test('parseArticleImages membaca images dan fallback ke image_url', () {
    expect(
      parseArticleImages({
        'image_url': 'https://example.com/cover.jpg',
        'images': [
          'https://example.com/1.jpg',
          'https://example.com/2.jpg',
        ],
      }),
      ['https://example.com/1.jpg', 'https://example.com/2.jpg'],
    );

    expect(
      parseArticleImages({
        'image_url': 'https://example.com/cover.jpg',
      }),
      ['https://example.com/cover.jpg'],
    );

    expect(parseArticleImages({}), isEmpty);
  });

  testWidgets('ArticleImageSlider menampilkan slide dan indikator saat > 1 foto', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ArticleImageSlider(
            images: [
              'https://example.com/1.jpg',
              'https://example.com/2.jpg',
              'https://example.com/3.jpg',
            ],
            height: 220,
          ),
        ),
      ),
    );

    expect(find.text('1 / 3'), findsOneWidget);
    expect(find.byTooltip('Foto berikutnya'), findsOneWidget);
    expect(find.byTooltip('Foto sebelumnya'), findsNothing);

    await tester.tap(find.byTooltip('Foto berikutnya'));
    await tester.pumpAndSettle();

    expect(find.text('2 / 3'), findsOneWidget);
    expect(find.byTooltip('Foto sebelumnya'), findsOneWidget);
  });

  testWidgets('ArticleImageSlider fallback tanpa indikator untuk 1 foto', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ArticleImageSlider(
            images: ['https://example.com/only.jpg'],
            height: 220,
          ),
        ),
      ),
    );

    expect(find.byType(PageView), findsNothing);
    expect(find.byTooltip('Foto berikutnya'), findsNothing);
  });

  testWidgets('AuthPage memvalidasi Konfirmasi Password saat mode Masuk dan Daftar', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: newsTheme,
        home: const AuthPage(),
      ),
    );

    expect(find.text('Konfirmasi Password'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'contoh@email.com'),
      'ozi.tester@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Minimal 8 karakter'),
      'password123',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Ulangi password Anda'),
      'berbeda123',
    );

    await tester.ensureVisible(find.text('Masuk ke NewsHub'));
    await tester.tap(find.text('Masuk ke NewsHub'));
    await tester.pumpAndSettle();

    expect(find.text('Konfirmasi password tidak cocok'), findsOneWidget);

    await tester.ensureVisible(find.text('Daftar'));
    await tester.tap(find.text('Daftar'));
    await tester.pumpAndSettle();

    expect(find.text('Konfirmasi Password'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Masukkan nama lengkap'),
      'Ozi Tester',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'contoh@email.com'),
      'ozi.tester@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Minimal 8 karakter'),
      'password123',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Ulangi password Anda'),
      'berbeda123',
    );

    await tester.ensureVisible(find.text('Daftar Sekarang'));
    await tester.tap(find.text('Daftar Sekarang'));
    await tester.pumpAndSettle();

    expect(find.text('Konfirmasi password tidak cocok'), findsOneWidget);
  });
}
