import 'dart:io';

/// The code-structure rules, as code. Run with `dart run tool/check_architecture.dart`
/// (CI does) and read ARCHITECTURE.md for the reasoning behind each rule.

class Violation {
  const Violation(this.file, this.line, this.rule, this.message);

  final String file;
  final int line;
  final String rule;
  final String message;

  @override
  String toString() => '$file:$line: [$rule] $message';
}

enum Layer {
  core,
  design,
  domain,
  featureData,
  presentation,
  infraData,
  app,
  other,
}

class _Where {
  const _Where(this.layer, this.feature);

  final Layer layer;
  final String? feature;
}

final _importRe = RegExp(
  r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''',
  multiLine: true,
);
final _colorLiteral = RegExp(r'\bColor\(0x|\bColors\.(?!transparent\b)');
final _moneyDouble = RegExp(
  r'\bdouble\s+\w*(amount|balance|price|total|weight|minor)\w*',
  caseSensitive: false,
);

const _bannedInPureDart = [
  'package:flutter/',
  'package:flutter_riverpod',
  'package:riverpod',
  'package:go_router',
  'package:material_ui',
  'package:drift',
  'package:sqlite3',
  'dart:ui',
  'dart:io',
];

const _bannedInData = [
  'package:flutter/',
  'package:flutter_riverpod',
  'package:riverpod',
  'package:go_router',
  'package:material_ui',
  'dart:ui',
];

_Where _classify(String relPath) {
  final p = relPath.replaceAll(r'\', '/');
  if (p.startsWith('lib/core/')) return const _Where(Layer.core, null);
  if (p.startsWith('lib/design/')) return const _Where(Layer.design, null);
  if (p.startsWith('lib/data/')) return const _Where(Layer.infraData, null);
  if (p.startsWith('lib/app/') || p == 'lib/main.dart') {
    return const _Where(Layer.app, null);
  }
  final m = RegExp(r'^lib/features/([^/]+)/(domain|data|presentation)/')
      .firstMatch(p);
  if (m != null) {
    final layer = switch (m.group(2)) {
      'domain' => Layer.domain,
      'data' => Layer.featureData,
      _ => Layer.presentation,
    };
    return _Where(layer, m.group(1));
  }
  return const _Where(Layer.other, null);
}

/// Scans `<root>/lib` and returns every broken rule.
List<Violation> checkProject(Directory root) {
  final lib = Directory('${root.path}/lib');
  if (!lib.existsSync()) return const [];
  final out = <Violation>[];

  for (final entity in lib.listSync(recursive: true)) {
    if (entity is! File || !entity.path.endsWith('.dart')) continue;
    final rel = entity.path
        .substring(root.path.length + 1)
        .replaceAll(r'\', '/');
    if (rel.endsWith('.g.dart') ||
        rel.endsWith('.freezed.dart') ||
        rel.startsWith('lib/l10n/gen/')) {
      continue;
    }
    final here = _classify(rel);
    final text = entity.readAsStringSync();
    final lines = text.split('\n');

    int lineOf(int offset) => text.substring(0, offset).split('\n').length;

    for (final m in _importRe.allMatches(text)) {
      final target = m.group(1)!;
      final line = lineOf(m.start);
      void bad(String rule, String msg) =>
          out.add(Violation(rel, line, rule, msg));

      if (!target.startsWith('package:') && !target.startsWith('dart:')) {
        bad(
          'package-imports',
          'use package:pocket_flow/... imports, not relative ones ($target)',
        );
        continue;
      }

      // Third-party restrictions per layer.
      if (here.layer == Layer.core || here.layer == Layer.domain) {
        for (final b in _bannedInPureDart) {
          if (target.startsWith(b)) {
            bad(
              'pure-dart',
              '${here.layer.name} must stay pure Dart; do not import $target',
            );
          }
        }
      }
      if (here.layer == Layer.featureData || here.layer == Layer.infraData) {
        for (final b in _bannedInData) {
          if (target.startsWith(b)) {
            bad('data-no-ui', 'the data layer must not import $target');
          }
        }
      }

      // Cross-layer restrictions (only for our own package).
      if (!target.startsWith('package:pocket_flow/')) continue;
      final targetPath =
          'lib/${target.substring('package:pocket_flow/'.length)}';
      final there = _classify(targetPath);

      switch (here.layer) {
        case Layer.core:
          if (there.layer != Layer.core) {
            bad('core-isolated', 'core may only import core ($target)');
          }
        case Layer.domain:
          final ok = there.layer == Layer.core || there.layer == Layer.domain;
          if (!ok) {
            bad(
              'domain-isolated',
              'domain may import only core and other features\' domain ($target)',
            );
          }
        case Layer.featureData:
          final ok =
              there.layer == Layer.core ||
              there.layer == Layer.domain ||
              there.layer == Layer.infraData ||
              (there.layer == Layer.featureData &&
                  there.feature == here.feature);
          if (!ok) {
            bad(
              'data-isolated',
              'a feature\'s data layer may import core, any domain, lib/data and its own data ($target)',
            );
          }
        case Layer.infraData:
          final ok =
              there.layer == Layer.core ||
              there.layer == Layer.domain ||
              there.layer == Layer.infraData;
          if (!ok) {
            bad(
              'data-isolated',
              'lib/data may import core, domain and itself ($target)',
            );
          }
        case Layer.presentation:
          if (there.layer == Layer.featureData ||
              there.layer == Layer.infraData) {
            bad(
              'presentation-no-data',
              'presentation reaches data only through providers in lib/app/di.dart ($target)',
            );
          }
          if (there.layer == Layer.presentation &&
              there.feature != here.feature &&
              !targetPath.endsWith('_providers.dart')) {
            bad(
              'presentation-cross-feature',
              'only another feature\'s *_providers.dart may be imported, not its screens or widgets ($target)',
            );
          }
        case Layer.design:
          if (there.layer == Layer.domain ||
              there.layer == Layer.featureData ||
              there.layer == Layer.presentation ||
              there.layer == Layer.infraData ||
              there.layer == Layer.app) {
            bad(
              'design-isolated',
              'lib/design must not depend on features or the app ($target)',
            );
          }
        case Layer.app || Layer.other:
          break;
      }
    }

    // Line rules.
    for (var i = 0; i < lines.length; i++) {
      final l = lines[i];
      final trimmed = l.trimLeft();
      if (trimmed.startsWith('//')) continue;
      if (here.layer != Layer.design && _colorLiteral.hasMatch(l)) {
        out.add(
          Violation(
            rel,
            i + 1,
            'tokens-only',
            'colours come from lib/design/tokens.dart, not literals',
          ),
        );
      }
      if (rel != 'lib/core/clock.dart' && l.contains('DateTime.now()')) {
        out.add(
          Violation(
            rel,
            i + 1,
            'inject-clock',
            'use the injected Clock instead of DateTime.now()',
          ),
        );
      }
      if (_moneyDouble.hasMatch(l)) {
        out.add(
          Violation(
            rel,
            i + 1,
            'no-double-money',
            'money and weight are integers (minor units, milligrams), never double',
          ),
        );
      }
    }
  }
  out.sort(
    (a, b) =>
        a.file != b.file ? a.file.compareTo(b.file) : a.line.compareTo(b.line),
  );
  return out;
}
