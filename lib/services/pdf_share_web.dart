import 'dart:typed_data';

import 'package:share_plus/share_plus.dart';

/// Shares or downloads [bytes] as a PDF on Web without `dart:io`.
Future<void> sharePdfBytes({
  required Uint8List bytes,
  required String fileName,
  required String subject,
}) async {
  final file = XFile.fromData(
    bytes,
    name: fileName,
    mimeType: 'application/pdf',
  );
  await Share.shareXFiles([file], subject: subject);
}
