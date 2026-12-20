import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Implementasi operasi file lokal untuk Android, iOS, Windows, macOS, Linux.
Widget? buildLocalFileImage(
  String path, {
  required BoxFit fit,
  required Widget Function(BuildContext, Object, StackTrace?) errorBuilder,
}) {
  if (path.isEmpty) return null;
  final file = File(path);
  if (!file.existsSync()) return null;
  return Image.file(file, fit: fit, errorBuilder: errorBuilder);
}

ImageProvider? localFileImageProvider(String path) {
  if (path.isEmpty) return null;
  final file = File(path);
  if (!file.existsSync()) return null;
  return FileImage(file);
}

Future<String?> saveBytesToAppDir(
  List<int> bytes, {
  required String subFolder,
  required String prefix,
  required String ext,
}) async {
  final dir = await getApplicationDocumentsDirectory();
  final folder = Directory(p.join(dir.path, subFolder));
  if (!await folder.exists()) await folder.create(recursive: true);
  final cleanExt = ext.isEmpty ? '.jpg' : ext;
  final file = File(
    p.join(folder.path, '${prefix}_${DateTime.now().millisecondsSinceEpoch}$cleanExt'),
  );
  await file.writeAsBytes(bytes);
  return file.path;
}

Future<String?> copyFileToAppDir(
  String sourcePath, {
  required String subFolder,
  required String prefix,
}) async {
  final dir = await getApplicationDocumentsDirectory();
  final target = Directory(p.join(dir.path, subFolder));
  if (!await target.exists()) await target.create(recursive: true);
  final ext = p.extension(sourcePath).isEmpty ? '.jpg' : p.extension(sourcePath);
  final saved = await File(sourcePath).copy(
    p.join(target.path, '${prefix}_${DateTime.now().millisecondsSinceEpoch}$ext'),
  );
  return saved.path;
}
