import 'dart:io';

Future<String> exportTextFile({
  required String content,
  required String filename,
  required String mimeType,
}) async {
  final dir = Directory.systemTemp;
  final file = File('${dir.path}${Platform.pathSeparator}$filename');
  await file.writeAsString(content);
  return 'Saved to ${file.path}';
}
