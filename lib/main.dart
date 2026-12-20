import 'package:material_ui/material_ui.dart';

import 'data/db_init_stub.dart' if (dart.library.io) 'data/db_init_io.dart';
import 'data/session.dart';
import 'screens/main_screen.dart';
import 'screens/sign_in_screen.dart';
import 'screens/sign_up_screen.dart';
import 'screens/welcome_screen.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // SQLite di Windows/Linux desktop memakai sqflite_common_ffi.
  // Pada Web, pemanggilan ini menjadi no-op dan memakai penyimpanan lokal Web.
  initDesktopDatabase();

  // Cek sesi login yang tersimpan di SharedPreferences.
  final isSignIn = await Session.restore();

  runApp(AniVerseApp(initialRoute: isSignIn ? '/main' : '/'));
}

class AniVerseApp extends StatelessWidget {
  final String initialRoute;
  const AniVerseApp({super.key, required this.initialRoute});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AniVerse',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      // Routing dengan named route (materi Navigasi dan Routing)
      initialRoute: initialRoute,
      routes: {
        '/': (context) => const WelcomeScreen(),
        '/signin': (context) => const SignInScreen(),
        '/signup': (context) => const SignUpScreen(),
        '/main': (context) => const MainScreen(),
      },
    );
  }
}
