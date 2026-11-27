import 'dart:io';

import 'architecture_rules.dart';

void main() {
  final violations = checkProject(Directory.current);
  if (violations.isEmpty) {
    stdout.writeln('Architecture OK');
    return;
  }
  for (final v in violations) {
    stderr.writeln(v);
  }
  stderr.writeln(
    '\n${violations.length} architecture violation(s). See ARCHITECTURE.md.',
  );
  exit(1);
}
