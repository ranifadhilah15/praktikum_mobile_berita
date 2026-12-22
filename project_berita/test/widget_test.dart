import 'package:flutter_test/flutter_test.dart';
import 'package:project_berita/api.dart';
import 'package:project_berita/auth.dart';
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

  testWidgets('UserAvatar menampilkan inisial dan avatar preset dengan benar', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: newsTheme,
        home: const Scaffold(
          body: Column(
            children: [
              UserAvatar(name: 'Redaksi NewsHub', size: 48),
              UserAvatar(
                name: 'Pembaca Demo',
                avatarUrl: 'preset:ocean',
                size: 48,
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('R'), findsOneWidget);
    expect(find.byIcon(Icons.person_rounded), findsOneWidget);
  });

  testWidgets('NewsCard memakai ukuran foto berita yang seragam', (
    tester,
  ) async {
    const sample = {
      'id': 1,
      'title': 'Judul Berita Uji',
      'content': 'Konten berita panjang untuk pengujian tata letak kartu.',
      'category': 'Teknologi',
      'author': 'Redaksi NewsHub',
      'created_at': '2026-12-14 08:00:00',
      'image_url': '',
      'likes': 2,
      'comment_count': 1,
    };

    await tester.pumpWidget(
      MaterialApp(
        theme: newsTheme,
        home: Scaffold(
          body: SingleChildScrollView(
            child: Column(
              children: [
                NewsCard(sample, () {}, featured: true),
                NewsCard(sample, () {}, featured: false),
              ],
            ),
          ),
        ),
      ),
    );

    final images = tester.widgetList<NewsImage>(find.byType(NewsImage)).toList();
    expect(images, hasLength(2));
    expect(images[0].height, kNewsCardImageHeight);
    expect(images[1].height, kNewsCardImageHeight);
  });

  testWidgets('Dialog Ubah Foto Profil menutup aman saat Simpan ditekan', (
    tester,
  ) async {
    final previousUser = api.user;
    final previousToken = api.token;

    tester.view.physicalSize = const Size(1280, 1200);
    tester.view.devicePixelRatio = 1.0;

    addTearDown(() {
      api.user = previousUser;
      api.token = previousToken;
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    api.user = {
      'id': 2,
      'name': 'Pembaca Demo',
      'email': 'member@example.com',
      'role': 'member',
      'avatar_url': 'preset:ocean',
    };
    api.token = 'dummy';

    await tester.pumpWidget(
      MaterialApp(
        theme: newsTheme,
        home: Scaffold(
          body: ProfilePage(
            changed: () {},
            profileUpdated: () {},
          ),
        ),
      ),
    );

    await tester.ensureVisible(find.text('Ubah Foto Profil'));
    await tester.tap(find.text('Ubah Foto Profil'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextFormField),
      'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=300',
    );
    await tester.pump();

    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(tester.takeException(), isNull);
  });
}