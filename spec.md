# Spec: Architecture improvements

Status: proposed. Source: the architecture review of 2026-11-27 (9 items). Each current-state claim below was checked against the code on branch `t3/architecture-improvements-review`. Rules this spec must keep are in `ARCHITECTURE.md`; the checker is `dart run tool/check_architecture.dart`.

## 1. Goal

Keep the existing clean architecture and make four things better:

- Business logic can be tested without building a Riverpod graph.
- Reads stay cheap as the transaction table grows.
- Settings load and save correctly, including when the user acts during startup.
- Screen state and errors stay manageable as features are added.

Non-goals: rewriting layers, changing the Riverpod or Drift choice, adding the event bus now (R8 is deferred), or changing any visible UI behaviour except where a bug is fixed.

## 2. Principles

- Each PR is small and states which requirement (R1 to R9) it implements (CLAUDE.md section 13).
- `domain/` and `data/` stay pure Dart. R1, R4, R5, R6 and R7 touch only `domain/`, `data/` and `core/`, so they must keep passing `check_architecture`.
- Money stays integer. Any SQL aggregate returns `INTEGER` minor units, never `REAL`.
- Derived numbers stay computed in use cases, not stored.
- Every requirement ships with tests. Data-layer behaviour is tested against in-memory Drift.

## 3. Current state (verified)

- `FailureCode` is a single enum in `lib/core/result.dart`, used by `add_transaction.dart`, `create_account.dart`, `add_transaction_screen.dart` and `add_account_screen.dart`.
- `AddTransaction` takes `AccountRepository? _accounts`; null skips the currency check.
- `DriftTransactionRepository.watchNetFlowMinorByAccount()` (`lib/features/transactions/data/drift_transaction_repository.dart`, line 32) watches all rows and folds them in Dart.
- `todaySummaryProvider` (`lib/features/today/presentation/today_providers.dart`) is `autoDispose`. It calls `buildTodaySummary` inline. That function sums the selected-range list for income and expenses, and the day list for `spentToday`.
- `selectedRangeProvider` and `revealedCardsProvider` are not `autoDispose`. The comment on `revealedCardsProvider` says it is not saved, so each launch starts hidden. It says nothing about leaving the screen.
- `ledgerProvider` (per day) and `rangeLedgerProvider` (per span) in `lib/features/transactions/presentation/transaction_providers.dart` both call `watchRange` with no limit.
- Settings are persisted to a file: `settingsStoreProvider` in `lib/app/di.dart` builds a `FileSettingsStore` writing `settings.json`. CLAUDE.md section 14 ("in memory only") is out of date.
- `SettingsNotifier` (`lib/features/settings/presentation/settings_providers.dart`) starts a `Future.microtask` load in `build()`. The load result is dropped if `state` changed in the meantime. `save(...)` is called with `.ignore()`.
- `AccountRepository` has `watchAll`, `byId` (one-shot) and no `watchById`.
- Existing tests: `test/features/today/safe_to_spend_test.dart`, `test/features/assets/net_worth_test.dart`, `test/features/transactions/add_transaction_test.dart`, `test/features/accounts/create_account_test.dart`, `test/features/settings_store_test.dart`, `test/data/database_test.dart`, `test/tool/architecture_test.dart`. There are no provider tests for Today or Assets, and no repository tests for transactions or accounts yet.

## 4. Requirements

### R1. Use-case classes for derived values (High) — Done

Implemented `GetTodaySummary` (`lib/features/today/domain/get_today_summary.dart`) and `GetNetWorth` (`lib/features/assets/domain/get_net_worth.dart`), wired via `getTodaySummaryProvider` and `getNetWorthProvider` in `lib/app/di.dart`. Tested directly with `FixedClock` in `test/features/today/get_today_summary_test.dart` and `test/features/assets/get_net_worth_test.dart` without `ProviderContainer`.

### R2. Aggregate net flow in SQL (High) — Done

Implemented SQL `GROUP BY` net-flow aggregation in `DriftTransactionRepository.watchNetFlowMinorByAccount()` (`lib/features/transactions/data/drift_transaction_repository.dart`) with `FlowTotals` and regression tests in `test/data/transaction_repository_test.dart`.

### R3. Settings load without races (Medium) — Done

Converted `SettingsNotifier` (`lib/features/settings/presentation/settings_providers.dart`) to `AsyncNotifier<AppSettings>` with `build()` returning `settingsStore.load()`, `change(...)` awaiting the loaded state before applying edits and counting save failures in settingsSaveFailuresProvider (the app shows a snackbar for each) while keeping the in-memory value, and `currentSettingsProvider` providing defaults during startup. Tested in `test/features/settings/settings_notifier_test.dart`.

### R4. Add `watchById` to `AccountRepository` (Medium) — Done

Added `Stream<Account?> watchById(String id)` to `AccountRepository` and `DriftAccountRepository`, and switched account detail consumption to `watchById`. Tested in `test/data/account_repository_test.dart`.

### R5. Pagination for transaction ranges (Medium) — Done

Added optional `limit` and `offset` to `watchRange`, added `watchSumRangeMinor` and `FlowTotals`, updated `rangeTotalsProvider` and `todaySummaryProvider` to aggregate whole ranges in SQL, and added `ledgerLimitProvider` (page size 100) with a show-more action in `TodayLedger` (hiding day totals on partial days). Tested in `test/data/transaction_repository_test.dart`.

### R6. Namespace failure codes (Low to Medium) — Re-scoped

Decided to keep the single `FailureCode` enum in `lib/core/result.dart`. Splitting into per-feature enums behind a marker interface in `core/` would lose exhaustive `switch` checking across screens.

### R7. Make the currency validator required in `AddTransaction` (Low) — Done

Made the `AccountRepository` parameter required in `AddTransaction` (`lib/features/transactions/domain/add_transaction.dart`) and updated `test/features/transactions/add_transaction_test.dart`.

### R8. Domain event bus (Deferred)

Not implemented now. Revisit when planned payments (`autoRecord`), recurring transactions or budgets need post-write side effects. First try a direct use-case call from the composition root (`app/`). Add a bus only when two or more features must react to the same write. If built, it lives in `app/` or `core/`, and features never import each other's `domain/` for it.

### R9. Consistent `autoDispose` for screen state (Low) — Blocked

Blocked on the product question in section 8 (whether `selectedRangeProvider` and `revealedCardsProvider` should reset on leaving Today or survive a tab switch). Both providers are left unchanged for now.

## 5. Sequencing

1. R2, with its regression test written first. Self-contained and the largest performance risk.
2. R3. Fixes correctness, and is contained in presentation.
3. R4 and R7 together. Both are small and touch the same repository and use case.
4. R1, then R5. R5 changes what the summary receives, so it follows R1.
5. R6, then R9.
6. R8 stays deferred.

Each step ends with `dart format .`, `flutter analyze`, `dart run tool/check_architecture.dart` and `flutter test` passing.

## 6. Test plan

| Req | Test | Status | Path |
|---|---|---|---|
| R1 | Use-case unit tests | done | `test/features/today/get_today_summary_test.dart`, `test/features/assets/get_net_worth_test.dart` |
| R1 | Existing domain tests | done | `test/features/today/safe_to_spend_test.dart`, `test/features/assets/net_worth_test.dart` |
| R2 | Flow regression vs Dart fold | done | `test/data/transaction_repository_test.dart` |
| R3 | Load ordering, failing save counted, first frame | done | `test/features/settings/settings_notifier_test.dart`, `test/features/settings_store_test.dart` |
| R4 | `watchById` stream | done | `test/data/account_repository_test.dart` |
| R5 | Paging, aggregate totals | done | `test/data/transaction_repository_test.dart` |
| R6 | Error mapping, analyzer exhaustiveness | re-scoped (unchanged) | `test/features/transactions/add_transaction_test.dart`, `test/features/accounts/create_account_test.dart` |
| R7 | Currency mismatch with required lookup | done | `test/features/transactions/add_transaction_test.dart` |
| R9 | Provider lifetime | blocked | `test/features/today/` |

Also keep `test/tool/architecture_test.dart` green.

## 7. Done when

- R1 to R7 and R9 are merged in small PRs, each naming its requirement.
- The `ARCHITECTURE.md` rule table is unchanged, unless a PR adds a rule with its checker test.
- R8 is still deferred, or has a recorded decision.
- The review's summary table shows which items are done.

## 8. Open questions

1. **R9:** should the selected range and revealed cards reset when the user leaves Today, or survive a tab switch? This decides the `autoDispose` choice.
2. **R5:** is a page size of 100 right for the Today ledger, or should it match the design's visible rows?
3. **R3:** should a failed save show the user an error, or fail silently with the in-memory value kept? Section 4 assumes the caller shows it.

Resolved since the first draft: settings persistence is on disk (`FileSettingsStore`), so R3 uses the save-error tests as written.
