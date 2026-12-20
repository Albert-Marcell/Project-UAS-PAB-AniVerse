import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:aniverse/main.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('AniVerse app renders welcome screen', (WidgetTester tester) async {
    await tester.pumpWidget(const AniVerseApp(initialRoute: '/'));
    expect(find.byType(AniVerseApp), findsOneWidget);
  });
}
