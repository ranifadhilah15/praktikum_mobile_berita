import 'package:flutter_test/flutter_test.dart';
import 'package:project_berita/reader.dart';
import 'package:project_berita/ui.dart';
import 'package:flutter/material.dart';

void main() {
  test('NewsHub mendukung Light dan Dark Mode', () {
    expect(newsTheme.brightness, Brightness.light);
    expect(newsDarkTheme.brightness, Brightness.dark);
  });

  testWidgets('Beranda menampilkan sapaan sesuai nama member yang login', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: newsTheme,
        home: const Scaffold(
          body: ReaderHeroBanner(),
        ),
      ),
    );

    expect(find.textContaining('Halo,'), findsNothing);
    expect(find.text('Satu Tempat,\nSejuta Wawasan.'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        theme: newsTheme,
        home: const Scaffold(
          body: ReaderHeroBanner(memberName: 'Pembaca Demo'),
        ),
      ),
    );

    expect(find.text('Halo, Pembaca Demo!'), findsOneWidget);
    expect(find.text('Selamat datang kembali di NewsHub.'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        theme: newsTheme,
        home: const Scaffold(
          body: ReaderHeroBanner(memberName: 'Siti Aminah'),
        ),
      ),
    );

    expect(find.text('Halo, Siti Aminah!'), findsOneWidget);
  });
}