import 'package:material_ui/material_ui.dart';

/// Stub operasi file lokal untuk platform Web.
Widget? buildLocalFileImage(
  String path, {
  required BoxFit fit,
  required Widget Function(BuildContext, Object, StackTrace?) errorBuilder,
}) =>
    null;

ImageProvider? localFileImageProvider(String path) => null;

Future<String?> saveBytesToAppDir(
  List<int> bytes, {
  required String subFolder,
  required String prefix,
  required String ext,
}) async =>
    null;

Future<String?> copyFileToAppDir(
  String sourcePath, {
  required String subFolder,
  required String prefix,
}) async =>
    null;
