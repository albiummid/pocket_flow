import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/architecture_rules.dart';

void main() {
  test('the real codebase follows every structure rule', () {
    final violations = checkProject(Directory.current);
    expect(violations, isEmpty, reason: violations.join('\n'));
  });

  group('the checker catches what it should', () {
    late Directory tmp;

    setUp(() => tmp = Directory.systemTemp.createTempSync('arch_test'));
    tearDown(() => tmp.deleteSync(recursive: true));

    Set<String> rulesFor(Map<String, String> files) {
      files.forEach((path, content) {
        final f = File('${tmp.path}/$path')..createSync(recursive: true);
        f.writeAsStringSync(content);
      });
      return checkProject(tmp).map((v) => v.rule).toSet();
    }

    test('domain importing Flutter, Riverpod or drift', () {
      expect(
        rulesFor({
          'lib/features/a/domain/x.dart': "import 'package:flutter/widgets.dart';\nimport 'package:drift/drift.dart';\n",
        }),
        contains('pure-dart'),
      );
    });

    test('domain importing its own data layer', () {
      expect(
        rulesFor({
          'lib/features/a/domain/x.dart':
              "import 'package:pocket_flow/features/a/data/y.dart';\n",
          'lib/features/a/data/y.dart': '',
        }),
        contains('domain-isolated'),
      );
    });

    test('one feature importing another feature\'s data', () {
      expect(
        rulesFor({
          'lib/features/a/data/x.dart':
              "import 'package:pocket_flow/features/b/data/y.dart';\n",
          'lib/features/b/data/y.dart': '',
        }),
        contains('data-isolated'),
      );
    });

    test('presentation reaching into data instead of using providers', () {
      expect(
        rulesFor({
          'lib/features/a/presentation/x.dart':
              "import 'package:pocket_flow/features/a/data/y.dart';\n",
          'lib/features/a/data/y.dart': '',
        }),
        contains('presentation-no-data'),
      );
    });

    test(
      'presentation importing another feature\'s screen (providers are fine)',
      () {
        final bad = rulesFor({
          'lib/features/a/presentation/x.dart': "import 'package:pocket_flow/features/b/presentation/screen.dart';\n",
          'lib/features/b/presentation/screen.dart': '',
        });
        expect(bad, contains('presentation-cross-feature'));
      },
    );

    test('design depending on a feature', () {
      expect(
        rulesFor({
          'lib/design/w.dart':
              "import 'package:pocket_flow/features/a/domain/x.dart';\n",
          'lib/features/a/domain/x.dart': '',
        }),
        contains('design-isolated'),
      );
    });

    test(
      'colour literals, DateTime.now() and double money outside their homes',
      () {
        final rules = rulesFor({
          'lib/features/a/presentation/x.dart': 'final c = Color(0xFF000000);\nfinal n = DateTime.now();\ndouble totalAmount = 1;\n',
        });
        expect(
          rules,
          containsAll(['tokens-only', 'inject-clock', 'no-double-money']),
        );
      },
    );

    test('relative imports', () {
      expect(
        rulesFor({'lib/core/x.dart': "import 'y.dart';\n"}),
        contains('package-imports'),
      );
    });

    test('allowed things are not flagged', () {
      final rules = rulesFor({
        'lib/core/clock.dart': 'final n = DateTime.now();\n',
        'lib/design/tokens.dart': 'const c = Color(0xFF000000);\n',
        'lib/features/a/domain/x.dart': "import 'package:pocket_flow/core/money.dart';\nimport 'package:pocket_flow/features/b/domain/y.dart';\n",
        'lib/features/b/domain/y.dart': '',
        'lib/core/money.dart': '',
        'lib/features/a/presentation/s.dart': "import 'package:pocket_flow/features/b/presentation/b_providers.dart';\nimport 'package:pocket_flow/app/di.dart';\n",
        'lib/features/b/presentation/b_providers.dart': '',
        'lib/app/di.dart': '',
      });
      expect(rules, isEmpty);
    });
  });
}
