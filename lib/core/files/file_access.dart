import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Save and open dialogs, behind an interface so tests can fake them.
abstract interface class FileAccess {
  /// Asks where to save [bytes]; returns a display path, or `null` if the
  /// user cancelled.
  Future<String?> save({required String fileName, required Uint8List bytes, required String mimeType});

  /// Asks for a file to open; returns its bytes, or `null` if cancelled.
  Future<Uint8List?> open();
}

class PlatformFileAccess implements FileAccess {
  const PlatformFileAccess();

  @override
  Future<String?> save({required String fileName, required Uint8List bytes, required String mimeType}) async {
    final uri = await FilePicker.saveFile(fileName: fileName, bytes: bytes, mimeType: mimeType);
    if (uri == null) return null;
    return uri.scheme == 'file' ? uri.toFilePath() : uri.toString();
  }

  @override
  Future<Uint8List?> open() async {
    final file = await FilePicker.pickFile();
    return file?.readAsBytes();
  }
}

final fileAccessProvider = Provider<FileAccess>((ref) => const PlatformFileAccess());
