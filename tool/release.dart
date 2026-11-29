import 'dart:io';

enum BumpKind { patch, minor, major }

final class ParsedVersion {
  const ParsedVersion({
    required this.major,
    required this.minor,
    required this.patch,
    required this.build,
  });

  final int major;
  final int minor;
  final int patch;
  final int build;

  String get semver => '$major.$minor.$patch';
  String get full => '$major.$minor.$patch+$build';
  String get tag => 'v$semver';

  ParsedVersion bump(BumpKind kind) {
    return switch (kind) {
      BumpKind.patch => ParsedVersion(
        major: major,
        minor: minor,
        patch: patch + 1,
        build: build + 1,
      ),
      BumpKind.minor => ParsedVersion(
        major: major,
        minor: minor + 1,
        patch: 0,
        build: build + 1,
      ),
      BumpKind.major => ParsedVersion(
        major: major + 1,
        minor: 0,
        patch: 0,
        build: build + 1,
      ),
    };
  }
}

void main(List<String> args) {
  final bumpArg = args.where((a) => !a.startsWith('--')).toList();
  if (bumpArg.length != 1) {
    _printUsage();
    exit(64);
  }

  final BumpKind kind;
  switch (bumpArg.single) {
    case 'patch':
      kind = BumpKind.patch;
    case 'minor':
      kind = BumpKind.minor;
    case 'major':
      kind = BumpKind.major;
    default:
      stderr.writeln('Unknown bump kind: ${bumpArg.single}');
      _printUsage();
      exit(64);
  }

  final flags = args.where((a) => a.startsWith('--')).toSet();
  const knownFlags = {
    '--dry-run',
    '--skip-checks',
    '--no-push',
    '--allow-dirty',
    '--help',
  };
  final unknownFlags = flags.difference(knownFlags);
  if (unknownFlags.isNotEmpty) {
    stderr.writeln('Unknown flag(s): ${unknownFlags.join(', ')}');
    _printUsage();
    exit(64);
  }
  if (flags.contains('--help')) {
    _printUsage();
    return;
  }

  final dryRun = flags.contains('--dry-run');
  final skipChecks = flags.contains('--skip-checks');
  final noPush = flags.contains('--no-push');
  final allowDirty = flags.contains('--allow-dirty');

  final pubspecFile = File('pubspec.yaml');
  if (!pubspecFile.existsSync()) {
    stderr.writeln('pubspec.yaml not found. Run from the repository root.');
    exit(1);
  }

  final pubspecText = pubspecFile.readAsStringSync();
  final versionRegex = RegExp(
    r'^version:\s*(\d+)\.(\d+)\.(\d+)\+(\d+)\s*$',
    multiLine: true,
  );
  final match = versionRegex.firstMatch(pubspecText);
  if (match == null) {
    stderr.writeln('Could not find "version: X.Y.Z+B" in pubspec.yaml.');
    exit(1);
  }

  final current = ParsedVersion(
    major: int.parse(match.group(1)!),
    minor: int.parse(match.group(2)!),
    patch: int.parse(match.group(3)!),
    build: int.parse(match.group(4)!),
  );
  final next = current.bump(kind);

  stdout.writeln('Current version : ${current.full}');
  stdout.writeln('Next version    : ${next.full} (tag: ${next.tag})');

  if (!dryRun && !allowDirty) {
    final status = _runCapture('git', ['status', '--porcelain']);
    if (status.trim().isNotEmpty) {
      stderr.writeln(
        'Working tree is not clean. Commit or stash changes first '
        '(or pass --allow-dirty).',
      );
      exit(1);
    }
  }

  final existingTag = _runCapture('git', ['tag', '-l', next.tag]).trim();
  if (existingTag == next.tag) {
    stderr.writeln('Git tag ${next.tag} already exists.');
    exit(1);
  }

  if (dryRun) {
    stdout.writeln('[dry-run] Would update pubspec.yaml to ${next.full}');
    if (!skipChecks) {
      stdout.writeln(
        '[dry-run] Would run format, analyze, architecture check, and tests',
      );
    }
    stdout.writeln(
      '[dry-run] Would commit "chore(release): ${next.tag}+${next.build}" '
      'and tag ${next.tag}',
    );
    if (!noPush) {
      stdout.writeln('[dry-run] Would run: git push origin HEAD --tags');
    }
    return;
  }

  final updatedPubspec = pubspecText.replaceFirst(
    versionRegex,
    'version: ${next.full}',
  );
  pubspecFile.writeAsStringSync(updatedPubspec);

  if (!skipChecks) {
    _runOrExit('dart', [
      'format',
      '--set-exit-if-changed',
      'lib',
      'test',
      'tool',
    ]);
    _runOrExit('flutter', ['analyze']);
    _runOrExit('dart', ['run', 'tool/check_architecture.dart']);
    _runOrExit('flutter', ['test']);
  }

  _runOrExit('git', ['add', 'pubspec.yaml']);
  _runOrExit('git', [
    'commit',
    '-m',
    'chore(release): ${next.tag}+${next.build}',
  ]);
  _runOrExit('git', ['tag', next.tag]);

  if (!noPush) {
    _runOrExit('git', ['push', 'origin', 'HEAD', '--tags']);
  }

  stdout.writeln('Released ${next.full} (${next.tag}).');
}

String _runCapture(String executable, List<String> arguments) {
  final result = Process.runSync(
    executable,
    arguments,
    runInShell: Platform.isWindows,
  );
  if (result.exitCode != 0) {
    stderr.writeln(result.stderr);
    exit(result.exitCode);
  }
  return result.stdout as String;
}

void _runOrExit(String executable, List<String> arguments) {
  stdout.writeln('> $executable ${arguments.join(' ')}');
  final result = Process.runSync(
    executable,
    arguments,
    runInShell: Platform.isWindows,
  );
  if ((result.stdout as String).isNotEmpty) {
    stdout.write(result.stdout);
  }
  if ((result.stderr as String).isNotEmpty) {
    stderr.write(result.stderr);
  }
  if (result.exitCode != 0) {
    exit(result.exitCode);
  }
}

void _printUsage() {
  stdout.writeln(
    'Usage: dart run tool/release.dart <patch|minor|major> '
    '[--dry-run] [--skip-checks] [--no-push] [--allow-dirty]',
  );
}
