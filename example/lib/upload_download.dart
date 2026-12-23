import 'dart:typed_data';

import 'package:dbas_filesystem/dbas_filesystem.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:file_picker/file_picker.dart';

Future<void> uploadFile(
  PlatformFile file,
  String destPath,
  DbasFileSystem fs,
) => fs.writeFileStream(destPath, file.readAsByteStream());

/// Returns `false` when the user cancels the save dialog. On the web there is
/// no dialog to cancel: the browser downloads the file and `saveFile` always
/// returns `null`.
Future<bool> downloadFile(String fileName, Uint8List bytes) async {
  final saved = await FilePicker.saveFile(
    dialogTitle: 'Save "$fileName"',
    fileName: fileName,
    bytes: bytes,
  );
  return kIsWeb || saved != null;
}
