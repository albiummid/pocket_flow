import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

final class PickedTextFile {
  const PickedTextFile({required this.name, required this.content});

  final String name;
  final String content;
}

/// Injectable platform adapter for picking and sharing backup/CSV files.
abstract interface class FilePortability {
  Future<PickedTextFile?> pickTextFile({required List<String> extensions});

  Future<void> shareTextFile({
    required String fileName,
    required String content,
    String? mimeType,
  });
}

final class PlatformFilePortability implements FilePortability {
  const PlatformFilePortability();

  @override
  Future<PickedTextFile?> pickTextFile({
    required List<String> extensions,
  }) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: extensions,
      withData: true,
    );
    if (result == null || result.files.isEmpty) return null;
    final file = result.files.first;
    String? content;
    if (file.bytes != null) {
      content = utf8.decode(file.bytes!, allowMalformed: true);
    } else if (file.path != null) {
      content = await File(file.path!).readAsString();
    }
    if (content == null) return null;
    return PickedTextFile(name: file.name, content: content);
  }

  @override
  Future<void> shareTextFile({
    required String fileName,
    required String content,
    String? mimeType,
  }) async {
    final dir = await getTemporaryDirectory();
    final target = File(p.join(dir.path, fileName));
    await target.writeAsString(content);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(target.path, mimeType: mimeType, name: fileName)],
      ),
    );
  }
}
