import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Guards against text being re-saved through the wrong encoding. UTF-8 text
/// read as Windows-1252 and written back turns an en dash into three Latin-1
/// characters, and a bullet into another three. A byte-order mark at the start
/// of a source file also breaks tools.
///
/// Patterns are written as escapes so this file does not match itself.
final _mojibake = [
  String.fromCharCodes([0x00E2, 0x20AC]),
  String.fromCharCodes([0x00C3]),
];

void main() {
  test('Dart and ARB sources are UTF-8 without a BOM or mojibake', () {
    final problems = <String>[];
    for (final root in ['lib', 'test']) {
      final files = Directory(root)
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart') || f.path.endsWith('.arb'));
      for (final f in files) {
        final bytes = f.readAsBytesSync();
        if (bytes.length >= 3 &&
            bytes[0] == 0xEF &&
            bytes[1] == 0xBB &&
            bytes[2] == 0xBF) {
          problems.add('${f.path}: has a UTF-8 byte-order mark');
        }
        final text = utf8.decode(bytes);
        for (final pattern in _mojibake) {
          if (text.contains(pattern)) {
            problems.add('${f.path}: contains mojibake "$pattern"');
          }
        }
      }
    }
    expect(problems, isEmpty);
  });
}
