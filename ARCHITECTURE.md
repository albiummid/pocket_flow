# Architecture and code-structure rules

These are the rules the code is held to. Most are checked by machine:
`dart run tool/check_architecture.dart` (CI runs it, and `test/tool/architecture_test.dart`
runs it as a unit test and proves it catches each violation). The rest are conventions
reviewers enforce.

## The shape

```
lib/
  core/        pure Dart: Money, Weight (units), formatting, Clock, Result
  design/      tokens, theme, typography, shared widgets (no feature code)
  data/        shared infrastructure: drift database, encrypted connection, seed
  features/<name>/
    domain/        entities, repository interfaces, use cases (pure Dart)
    data/          drift-backed repository implementations
    presentation/  providers, screens, widgets (Riverpod + Flutter)
  app/         composition root (di.dart), shell, router, app widget
  l10n/        ARB files (generated code lands in l10n/gen)
  main.dart
```

Dependencies point inward. Nothing in `domain/` knows about Flutter, Riverpod, drift or SQL.

```
presentation ──▶ domain ◀── data ──▶ lib/data (drift)
      │            ▲
      └──▶ design  └── core
app/ wires data into presentation (the only place that may do so)
```

## Rules (and how each is enforced)

| Rule id | Rule | Why |
|---|---|---|
| `core-isolated` | `core/` imports only `core/`. | It is the base everything shares. |
| `pure-dart` | `core/` and `domain/` import no Flutter, Material, Riverpod, go_router, drift, sqlite3, `dart:ui` or `dart:io`. | Switching state library or database must not touch business rules. |
| `domain-isolated` | `domain/` imports `core/` and other features' `domain/` only. | No upward or sideways leaks. |
| `data-no-ui` | Data layers import no Flutter, Material, Riverpod or go_router. | Repositories are testable with a plain Dart VM. |
| `data-isolated` | A feature's `data/` imports `core/`, any `domain/`, `lib/data/` and its own `data/`, never another feature's `data/` or any `presentation/`. | Features stay swappable. |
| `presentation-no-data` | `presentation/` never imports `data/` or `lib/data/`. It gets repositories through providers from `app/di.dart`. | One composition root, easy to fake in tests. |
| `presentation-cross-feature` | `presentation/` may import another feature's `*_providers.dart` and `domain/`, never its screens or widgets. Shared widgets go to `design/`. | Stops screens depending on each other. |
| `design-isolated` | `design/` imports no feature and not `app/`. | The design system is reusable and testable alone. |
| `package-imports` | Only `package:pocket_flow/...` imports, no relative ones. | One way to name a file; moves are safe. |
| `tokens-only` | No `Color(0x...)` or `Colors.*` outside `design/` (`Colors.transparent` is allowed). | Light, dark, pure black and custom accents all work. |
| `inject-clock` | No `DateTime.now()` except in `core/clock.dart`. Take a `Clock`. | "Today" and "overdue" are testable. |
| `no-double-money` | No `double` named amount, balance, price, total, weight or minor. | Money is integer minor units, weight integer milligrams. |

Lints (`analysis_options.yaml`) add strict types, `always_use_package_imports`, ordered imports and no `print`.

## Conventions (reviewed, not machine-checked)

1. **Money** is `Money(int minor, Currency)`. Weight is `Weight` in whole milligrams. Display units are conversions only. Parsing refuses extra decimals instead of rounding.
2. **Atomic writes.** Anything that changes balances happens inside one database transaction, in the repository.
3. **Derived numbers are computed, never stored.** Balances, net worth, free money and safe-to-spend are use-case functions over stored facts.
4. **Enums in the database are stored by `name`** and mapped in the repository, so renaming a Dart enum cannot rewrite the schema silently. Every schema change gets a migration step and a test.
5. **Use cases return `Result`** with a `FailureCode`. Domain code never builds user-facing text; presentation maps codes to localized strings.
6. **Strings are localized** (English and Bangla) from day one: add the key to both ARB files.
7. **Providers.** Repositories and use cases are provided from `app/di.dart`. Feature providers (`*_providers.dart`) expose read models. Screens do not build repositories.
8. **Backup format has its own version number**, separate from the app and the database schema.
9. **Accessibility.** Touch targets at least 44 (draw a smaller visual inside a 44 box). Text contrast at least 4.5:1. Real controls with semantic labels. Layouts must survive long Bangla labels and large text.
10. **One type scale and one icon scale** (`design/typography.dart`, `AppIconSize`). No ad hoc font sizes.
11. **Tests.** Domain logic is unit tested (money, formatting, units, parsers, use cases, decisions). Repositories are tested against in-memory drift. Screens get widget tests with fake repositories. A new rule or parser ships with its tests.

## Adding a feature

1. Create `features/<name>/{domain,data,presentation}`.
2. Domain first: entity (freezed), repository interface, use cases, and their tests.
3. If it persists: add tables to `lib/data/database/app_database.dart`, bump `schemaVersion` with a migration and test, write the repository in the feature's `data/`.
4. Wire it in `app/di.dart`.
5. Add `<name>_providers.dart` and screens in `presentation/`. Use tokens and shared widgets only.
6. Add the route in `app/router.dart`, strings to both ARB files, a widget test.
7. Run: `dart run build_runner build`, `flutter gen-l10n`, `dart format .`, `flutter analyze`, `dart run tool/check_architecture.dart`, `flutter test`.

## Changing the state library

Only `presentation/` and `app/` use Riverpod. To move to another library: replace the providers in `app/di.dart` and the `*_providers.dart` files and adapt the screens. `domain/`, `data/`, `core/` and `design/` do not change; the architecture checker already guarantees they do not import it.

## Known gaps

See "Codebase status" in `CLAUDE.md`.
