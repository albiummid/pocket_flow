import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  group('tool/release_notes.dart', () {
    late Directory tempDir;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('release_notes_test_');
    });

    tearDown(() {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    test('leads with What\'s New from matching version and folds commits', () {
      final changelog = File('${tempDir.path}/CHANGELOG.md')
        ..writeAsStringSync('''
# Changelog

## [Unreleased]

<!-- placeholder -->

---

## [0.1.4]

### Added

- **Icon**: Redesigned app icon.

### Fixed

- **Progress Bar**: Fixed accent colors.
''');
      final commits = File('${tempDir.path}/commits.txt')
        ..writeAsStringSync('''
## 0.1.4

### New Features

- **icon**: Redesign app icon

**Full Changelog**: [v0.1.3...v0.1.4](https://github.com/albiummid/pocket_flow/compare/v0.1.3...v0.1.4)
''');
      final output = File('${tempDir.path}/body.txt');

      final result = Process.runSync('dart', <String>[
        'run',
        'tool/release_notes.dart',
        'body',
        '--version',
        'v0.1.4',
        '--commits',
        commits.path,
        '--changelog',
        changelog.path,
        '--output',
        output.path,
      ], runInShell: Platform.isWindows);

      expect(result.exitCode, 0, reason: '${result.stderr}');
      final body = output.readAsStringSync();
      expect(body, contains("## What's New"));
      expect(body, contains('### Added'));
      expect(body, contains('- **Icon**: Redesigned app icon.'));
      expect(body, contains('<details>\n<summary>All changes</summary>'));
      expect(body, contains('### New Features'));
      expect(body, isNot(contains('## 0.1.4')));
      expect(body, isNot(contains('**Full Changelog**')));
    });

    test('falls back to Unreleased when version section is absent', () {
      final changelog = File('${tempDir.path}/CHANGELOG.md')
        ..writeAsStringSync('''
## [Unreleased]

### Added

- **Sync**: Offline sync support.
''');
      final commits = File('${tempDir.path}/commits.txt')
        ..writeAsStringSync('### New Features\n\n- **sync**: Add offline sync');
      final output = File('${tempDir.path}/body.txt');

      final result = Process.runSync('dart', <String>[
        'run',
        'tool/release_notes.dart',
        'body',
        '--version',
        'v0.2.0',
        '--commits',
        commits.path,
        '--changelog',
        changelog.path,
        '--output',
        output.path,
      ], runInShell: Platform.isWindows);

      expect(result.exitCode, 0, reason: '${result.stderr}');
      final body = output.readAsStringSync();
      expect(body, contains("## What's New"));
      expect(body, contains('- **Sync**: Offline sync support.'));
      expect(body, contains('<summary>All changes</summary>'));
    });

    test('falls back to commits only when changelog has no notes', () {
      final changelog = File('${tempDir.path}/CHANGELOG.md')
        ..writeAsStringSync('''
## [Unreleased]

<!-- empty -->
''');
      final commits = File('${tempDir.path}/commits.txt')
        ..writeAsStringSync('### Bug Fixes\n\n- **ui**: Fix overflow');
      final output = File('${tempDir.path}/body.txt');

      final result = Process.runSync('dart', <String>[
        'run',
        'tool/release_notes.dart',
        'body',
        '--version',
        'v0.2.0',
        '--commits',
        commits.path,
        '--changelog',
        changelog.path,
        '--output',
        output.path,
      ], runInShell: Platform.isWindows);

      expect(result.exitCode, 0, reason: '${result.stderr}');
      final body = output.readAsStringSync();
      expect(body, isNot(contains("## What's New")));
      expect(body, isNot(contains('<details>')));
      expect(body.trim(), '### Bug Fixes\n\n- **ui**: Fix overflow');
    });
  });
}
