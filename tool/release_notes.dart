import 'dart:io';

/// Builds GitHub release notes in Mornye's format:
/// - `## What's New` from `CHANGELOG.md` (matching `[version]` or `[Unreleased]`)
/// - `---`
/// - `<details><summary>All changes</summary>` with git-cliff's grouped commits.
///
/// When `CHANGELOG.md` has no non-comment notes for the version or Unreleased,
/// falls back to the commit list alone.

final _sectionRegex = RegExp(r'^## \[?([^\]\s]+)\]?');
final _trailingRuleRegex = RegExp(r'(\n[ \t]*-{3,}[ \t]*)+\s*$');
final _commitNoiseRegex = RegExp(
  r'^## [0-9][0-9.A-Za-z-]*$|^\*\*Full Changelog\*\*',
);
final _htmlCommentRegex = RegExp(r'<!--[\s\S]*?-->');

({String sectionName, String notes})? extractWrittenNotes(
  String changelog,
  String version,
) {
  final sections = <String, List<String>>{};
  List<String>? current;

  for (final line in changelog.split(RegExp(r'\r?\n'))) {
    final match = _sectionRegex.firstMatch(line);
    if (match != null) {
      final rawName = match.group(1)!;
      final name = rawName.replaceFirst(RegExp(r'^[vV]'), '').toLowerCase();
      // Keep only the first occurrence if a heading is repeated.
      current = sections.containsKey(name)
          ? null
          : sections.putIfAbsent(name, () => <String>[]);
    } else if (current != null) {
      current.add(line);
    }
  }

  final normalizedVersion = version
      .trim()
      .replaceFirst(RegExp(r'^[vV]'), '')
      .toLowerCase();

  for (final name in <String>[normalizedVersion, 'unreleased']) {
    final lines = sections[name];
    if (lines == null) continue;
    final withoutComments = lines.join('\n').replaceAll(_htmlCommentRegex, '');
    final text = withoutComments.replaceFirst(_trailingRuleRegex, '').trim();
    if (text.isNotEmpty) {
      return (sectionName: name, notes: text);
    }
  }
  return null;
}

String cleanCommitList(String text) {
  final lines = text
      .split(RegExp(r'\r?\n'))
      .map((line) => line.trimRight())
      .where((line) => !_commitNoiseRegex.hasMatch(line.trim()));
  return lines.join('\n').trim();
}

String buildReleaseBody({required String? notes, required String commits}) {
  if (notes == null || notes.isEmpty) {
    return commits;
  }
  final parts = <String>["## What's New", '', notes];
  if (commits.isNotEmpty) {
    parts.addAll(<String>[
      '',
      '---',
      '',
      '<details>',
      '<summary>All changes</summary>',
      '',
      commits,
      '',
      '</details>',
    ]);
  }
  return parts.join('\n');
}

void main(List<String> args) {
  final parsed = _parseArgs(args);
  if (parsed == null) {
    _printUsage();
    exit(64);
  }

  final changelogFile = File(parsed.changelogPath);
  final commitsFile = File(parsed.commitsPath);

  final changelog = changelogFile.existsSync()
      ? changelogFile.readAsStringSync()
      : '';
  final commits = commitsFile.existsSync()
      ? commitsFile.readAsStringSync()
      : '';

  final found = extractWrittenNotes(changelog, parsed.version);
  if (found != null) {
    stdout.writeln(
      'Release notes for ${parsed.version} come from the '
      '[${found.sectionName}] section of ${changelogFile.path}',
    );
  } else {
    stdout.writeln(
      'Warning: ${changelogFile.path} has no notes for ${parsed.version}; '
      'the release lists commits only.',
    );
  }

  final body = buildReleaseBody(
    notes: found?.notes,
    commits: cleanCommitList(commits),
  );
  final outputFile = File(parsed.outputPath);
  outputFile.parent.createSync(recursive: true);
  outputFile.writeAsStringSync(body.isEmpty ? '' : '$body\n');
}

({String version, String commitsPath, String changelogPath, String outputPath})?
_parseArgs(List<String> args) {
  String? version;
  String? commitsPath;
  var changelogPath = 'CHANGELOG.md';
  String? outputPath;

  for (var i = 0; i < args.length; i++) {
    final arg = args[i];
    if (arg == '--help' || arg == '-h') {
      return null;
    }
    if (arg == 'body') {
      continue;
    }
    if (i + 1 >= args.length) {
      stderr.writeln('Missing value for $arg');
      return null;
    }
    final value = args[++i];
    switch (arg) {
      case '--version':
        version = value;
      case '--commits':
        commitsPath = value;
      case '--changelog':
        changelogPath = value;
      case '--output':
        outputPath = value;
      default:
        stderr.writeln('Unknown option: $arg');
        return null;
    }
  }

  if (version == null || commitsPath == null || outputPath == null) {
    return null;
  }
  return (
    version: version,
    commitsPath: commitsPath,
    changelogPath: changelogPath,
    outputPath: outputPath,
  );
}

void _printUsage() {
  stdout.writeln(
    'Usage: dart run tool/release_notes.dart body '
    '--version <tag> --commits <path> --output <path> '
    '[--changelog <path>]',
  );
}
