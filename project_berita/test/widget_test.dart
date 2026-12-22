import 'package:flutter_test/flutter_test.dart';
import 'package:project_berita/reader.dart';
import 'package:project_berita/ui.dart';
import 'package:flutter/material.dart';

void main() {
  test('NewsHub mendukung Light dan Dark Mode', () {
    expect(newsTheme.brightness, Brightness.light);
    expect(newsDarkTheme.brightness, Brightness.dark);
  });

  test('formatIndonesianDate memformat tanggal ke format Indonesia', () {
    expect(
      formatIndonesianDate('2026-12-14 09:05:30'),
      '14 Desember 2026',
    );
    expect(
      formatIndonesianDate('2026-12-14 09:05:30', withTime: true),
      '14 Desember 2026 • 09:05',
    );
    expect(formatIndonesianDate('2026-01-05'), '5 Januari 2026');
    expect(formatIndonesianDate(''), '');
    expect(formatIndonesianDate(null), '');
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