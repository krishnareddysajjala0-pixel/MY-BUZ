import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:share_plus/share_plus.dart';

import 'backup_temp_stub.dart'
    if (dart.library.io) 'backup_temp_io.dart' as temp_io;

class BackupPreview {
  final String businessName;
  final int itemsCount;
  final int partiesCount;
  final int documentsCount;
  final int paymentsCount;
  final DateTime? exportedAt;

  const BackupPreview({
    required this.businessName,
    required this.itemsCount,
    required this.partiesCount,
    required this.documentsCount,
    required this.paymentsCount,
    this.exportedAt,
  });
}

/// Cross-platform `.json` backup file download, share (WhatsApp / Email / Drive
/// / any app), and file-picker restore helper for Android and Windows PC.
class BackupFileService {
  BackupFileService._();

  static String buildBackupFileName({String? businessName, DateTime? now}) {
    final ts = now ?? DateTime.now();
    String two(int n) => n.toString().padLeft(2, '0');
    final stamp =
        '${ts.year}-${two(ts.month)}-${two(ts.day)}_${two(ts.hour)}${two(ts.minute)}';
    final raw = (businessName ?? '').trim().toLowerCase();
    final slug = raw
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    if (slug.isEmpty) return 'MyBuz-Backup-$stamp.json';
    final shortSlug = slug.length > 24 ? slug.substring(0, 24) : slug;
    return 'MyBuz-Backup-$shortSlug-$stamp.json';
  }

  static BackupPreview inspectBackupJson(String rawJson) {
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Backup file must be a JSON object.');
    }
    final firms = decoded['firms'] as List<dynamic>? ?? [];
    String bizName = 'My Business';
    if (firms.isNotEmpty && firms.first is Map) {
      bizName = ((firms.first as Map)['name'] ?? 'My Business').toString();
    }
    final items = decoded['items'] as List<dynamic>? ?? [];
    final parties = decoded['parties'] as List<dynamic>? ?? [];
    final docs = decoded['documents'] as List<dynamic>? ?? [];
    final pays = decoded['payments'] as List<dynamic>? ?? [];
    final exportedStr = decoded['exportedAt']?.toString();
    return BackupPreview(
      businessName: bizName,
      itemsCount: items.length,
      partiesCount: parties.length,
      documentsCount: docs.length,
      paymentsCount: pays.length,
      exportedAt: exportedStr != null ? DateTime.tryParse(exportedStr) : null,
    );
  }

  /// Opens the native Save dialog (Android Storage Access Framework or Windows
  /// Save As dialog) to download the backup `.json` file onto phone/PC.
  static Future<Uri?> saveBackupToDevice({
    required String jsonContent,
    required String fileName,
  }) async {
    final bytes = utf8.encode(jsonContent);
    return FilePicker.saveFile(
      fileName: fileName,
      bytes: bytes,
      mimeType: 'application/json',
      dialogTitle: 'Save My Buz Backup File',
      windowsOptions: const WindowsOptions(saveExtensions: ['json']),
    );
  }

  /// Opens the native share sheet so users can share their backup `.json` file
  /// via WhatsApp, Telegram, Email, Google Drive, Quick Share, etc.
  static Future<ShareResult> shareBackupFile({
    required String jsonContent,
    required String fileName,
    String? businessName,
  }) async {
    final bytes = utf8.encode(jsonContent);
    final xFile = await temp_io.createShareableJsonFile(fileName, bytes);
    final label = (businessName ?? '').trim().isEmpty
        ? 'My Buz'
        : businessName!.trim();
    return SharePlus.instance.share(
      ShareParams(
        files: [xFile],
        subject: 'My Buz Backup — $label',
        text:
            'My Buz backup file ($fileName) for $label. Restore anytime inside Settings → Sync, Backup & Data → Restore Backup File.',
      ),
    );
  }

  /// Opens the native file picker to select a `.json` backup file to restore.
  static Future<({String fileName, String rawJson})?>
      pickBackupFileToRestore() async {
    final picked = await FilePicker.pickFile(
      dialogTitle: 'Select My Buz Backup (.json)',
      type: FileType.custom,
      allowedExtensions: const ['json'],
    );
    if (picked == null) return null;
    final bytes = await picked.readAsBytes();
    return (
      fileName: picked.name,
      rawJson: utf8.decode(bytes),
    );
  }
}
