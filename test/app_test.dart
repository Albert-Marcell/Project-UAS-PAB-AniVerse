import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:aniverse/data/database_helper.dart';
import 'package:aniverse/data/session.dart';
import 'package:aniverse/main.dart';

/// Menunggu operasi database (async nyata) selesai sampai [finder] muncul.
Future<void> waitFor(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 30 && finder.evaluate().isEmpty; i++) {
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    final dbFile = File(p.join(await getDatabasesPath(), 'aniverse.db'));
    if (dbFile.existsSync()) dbFile.deleteSync();
  });

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('database: seed, login, favorit', () async {
    final db = DatabaseHelper.instance;
    final admin = await db.login('admin@aniverse.com', 'admin123');
    expect(admin, isNotNull);
    expect(admin!.isAdmin, isTrue);
    expect(await db.login('admin@aniverse.com', 'salah'), isNull);

    final animes = await db.getLatestAnimes(limit: 8);
    expect(animes.length, 8);
    expect(await db.toggleFavorite(admin.id!, animes.first.id!), isTrue);
    expect((await db.getFavorites(admin.id!)).length, 1);
    expect(await db.toggleFavorite(admin.id!, animes.first.id!), isFalse);
  });

  testWidgets('alur login admin dan navigasi menu', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.6;
    addTearDown(tester.view.reset);

    await tester.runAsync(() async {
      await tester.pumpWidget(const AniVerseApp(initialRoute: '/'));
    });
    await tester.pump();
    expect(find.text('Get Started'), findsOneWidget);

    await tester.tap(find.text('Login'));
    // Animasi sakura berjalan terus, jadi cukup pump beberapa frame.
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(seconds: 1));

    await tester.enterText(find.byType(TextFormField).at(0), 'admin@aniverse.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'admin123');
    await tester.runAsync(() async {
      await tester.tap(find.text('Masuk'));
      await Future.delayed(const Duration(milliseconds: 500));
    });
    await tester.pump();
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 500)));
    await tester.pump(const Duration(seconds: 1));

    expect(Session.currentUser?.email, 'admin@aniverse.com');
    expect(find.text('Trending Anime'), findsOneWidget);
    expect(find.text('Kelola User'), findsOneWidget);

    // Tab List Anime
    await tester.tap(find.text('Anime'));
    await waitFor(tester, find.text('Top Anime Series'));
    expect(find.text('Top Anime Series'), findsOneWidget);
    expect(find.text('Tambah Anime'), findsOneWidget);

    // Tab Kelola User
    await tester.tap(find.text('Kelola User'));
    await waitFor(tester, find.textContaining('member@aniverse.com'));
    expect(find.textContaining('member@aniverse.com'), findsOneWidget);

    // Tab Profil
    await tester.tap(find.text('Profil'));
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 300)));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Administrator'), findsOneWidget);
    expect(find.text('Ubah Password'), findsWidgets);
  });
}
