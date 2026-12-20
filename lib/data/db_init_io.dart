import 'dart:io';

import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Inisialisasi SQLite FFI khusus untuk desktop (Windows/Linux).
void initDesktopDatabase() {
  if (Platform.isWindows || Platform.isLinux) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
}
