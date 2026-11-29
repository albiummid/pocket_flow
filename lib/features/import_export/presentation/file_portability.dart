import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

final class PickedTextFile {
  const PickedTextFile({required this.name, required this.content});

  final String name;
  final String content;
}

/// Injectable platform adapter for picking, saving, and sharing backup/CSV files.
abstract interface class FilePortability {
  Future<PickedTextFile?> pickTextFile({required List<String> extensions});

  Future<String?> saveTextFile({
    required String fileName,
    required String content,
    String? mimeType,
  });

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
    final initialDir = await _defaultPocketFlowDirPath();
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: extensions,
      initialDirectory: initialDir,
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
  Future<String?> saveTextFile({
    required String fileName,
    required String content,
    String? mimeType,
  }) async {
    final ext = p.extension(fileName).replaceFirst('.', '');
    final initialDir = await _defaultPocketFlowDirPath(createIfMissing: true);
    final bytes = Uint8List.fromList(utf8.encode(content));
    final savedPath = await FilePicker.platform.saveFile(
      dialogTitle: fileName,
      fileName: fileName,
      initialDirectory: initialDir,
      type: ext.isEmpty ? FileType.any : FileType.custom,
      allowedExtensions: ext.isEmpty ? null : [ext],
      bytes: bytes,
    );
    if (savedPath == null) return null;
    if (!Platform.isAndroid && !Platform.isIOS) {
      await File(savedPath).writeAsBytes(bytes, flush: true);
    }
    return savedPath;
  }

  Future<String?> _defaultPocketFlowDirPath({
    bool createIfMissing = false,
  }) async {
    try {
      final Directory? downloadsDir = Platform.isAndroid
          ? Directory('/storage/emulated/0/Download')
          : await getDownloadsDirectory();
      if (downloadsDir == null || !downloadsDir.existsSync()) return null;
      final pocketFlowDir = Directory(p.join(downloadsDir.path, 'pocket_flow'));
      if (createIfMissing && !pocketFlowDir.existsSync()) {
        pocketFlowDir.createSync(recursive: true);
      }
      return pocketFlowDir.existsSync()
          ? pocketFlowDir.path
          : downloadsDir.path;
    } on Object {
      return null;
    }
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
