import 'dart:typed_data';
import 'package:share_plus/share_plus.dart';

Future<XFile> createShareableJsonFile(String fileName, Uint8List bytes) async {
  return XFile.fromData(
    bytes,
    mimeType: 'application/json',
    name: fileName,
  );
}
