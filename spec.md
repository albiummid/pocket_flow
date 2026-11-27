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

### R1. Use-case classes for derived values (High)

Current state: `buildTodaySummary` (`lib/features/today/domain/today_summary.dart`) and `computeNetWorth` (`lib/features/assets/domain/net_worth.dart`) are free functions, called inline from providers.

Requirement:
- Add `GetTodaySummary` and `GetNetWorth` as `final class` use cases with a `call` method, in each feature's `domain/`.
- `GetTodaySummary` takes its dependencies (for example `Clock`) through its constructor. `call` takes the same inputs as `buildTodaySummary` does now.
- Provide both from `lib/app/di.dart`. Providers read the use case from there and do not construct it.
- The free functions may stay as the implementation or be inlined. Behaviour is identical either way.

Acceptance:
- New unit tests call the use cases directly with a `FakeClock`, with no `ProviderContainer`.
- `test/features/today/safe_to_spend_test.dart` and `test/features/assets/net_worth_test.dart` pass unchanged.
- Safe-to-spend, free money and net worth results are unchanged for the same inputs.

### R2. Aggregate net flow in SQL (High)

Current state: `watchNetFlowMinorByAccount()` watches the whole `transactions` table and folds every row in Dart on each change.

Requirement:
- Compute per-account net flow with a SQL `GROUP BY`, via `customSelect` with `readsFrom: {transactions}` or a DAO query.
- A transfer counts as an outflow from `account_id` and an inflow to `to_account_id`, as the Dart fold does now. The review's draft SQL uses `UNION ALL` of two grouped selects, which returns duplicate account keys. Wrap the union in an outer `SELECT account_id, SUM(flow) ... GROUP BY account_id`.
- Amounts stay `INTEGER` throughout.
- The `TransactionRepository` interface does not change.

Acceptance:
- New repository test (`test/data/transaction_repository_test.dart`) against in-memory Drift. The fixture covers income, expense, transfers with and without `to_account_id`, and several accounts. It is written and passing against the current Dart fold before the query changes, and kept as the regression test.
- The stream emits after an insert, update and delete.

### R3. Settings load without races (Medium)

Current state: as described in section 3. The microtask load can be dropped, and write errors are swallowed.

Requirement:
- Replace with an `AsyncNotifier<AppSettings>` whose `build()` returns `settingsStore.load()`.
- `update` awaits the current value, applies the change, sets `AsyncData(next)`, then awaits `save(next)`. A save error is rethrown to the caller. The in-memory value stays updated. The caller decides how to show the error (for example a snackbar). No logging framework is assumed, since none exists in the codebase.
- While loading, presentation uses `const AppSettings()` so the first frame renders. Do not block startup on the load.
- `settingsStoreProvider` remains the only persistence seam.

Acceptance:
- Extend `test/features/settings_store_test.dart`, or add a provider test, to cover:
  - a change made before `load()` completes is applied on top of the loaded value, not lost;
  - a `save` that throws rethrows from `update`, and the in-memory value still shows the change;
  - the first frame renders with defaults while loading.

### R4. Add `watchById` to `AccountRepository` (Medium)

Requirement:
- Add `Stream<Account?> watchById(String id)` to `lib/features/accounts/domain/account_repository.dart`.
- Implement it in the Drift repository by watching the single row. Keep `byId` for one-shot reads.
- Account detail screens switch to `watchById`.

Acceptance (`test/data/account_repository_test.dart`, new):
- After `upsert` of the watched account, the stream emits the new value. After `setArchived`, it emits the archived flag.

### R5. Pagination for transaction ranges (Medium)

Current state: `watchRange(from, to)` returns every matching row. The summary totals come from those same lists, so a page would change them.

Requirement:
- Add optional `limit` and `offset` to `watchRange`. Default is no limit, so existing callers are unchanged.
- Add a separate aggregate method, for example `Future<Map<TransactionKind, Money>> sumRange(from, to)` (a SQL `SUM` grouped by kind), so totals come from the full range, not the page.
- `buildTodaySummary` gets its income, expenses and `spentToday` from the aggregate, not from the list. The ledger list alone is paged.
- The Today ledger shows a first page of 100 and a "show more" action that raises the limit.
- Add `countRange(from, to)` for the paging UI if the design needs a total count.

Acceptance:
- Repository test (`test/data/transaction_repository_test.dart`): with 250 rows, `limit: 100, offset: 100` returns rows 101 to 200 in date order.
- Summary test (new, under `test/features/today/`): totals are identical with a page of 1 and with no limit.

### R6. Namespace failure codes (Low to Medium)

Current state: one `FailureCode` enum in `lib/core/result.dart` covers all features. Screens `switch` over all of it.

Requirement:
- Keep `Result<T>`. Split the enum per feature (`TransactionFailure`, `AccountFailure`) in each feature's `domain/`.
- `Failure` holds either through a marker type declared in `core/` (for example `abstract interface class FailureReason {}`), so `core/` imports no feature.
- Each feature's presentation maps its own codes to localized strings.
- Use a sealed hierarchy only if it makes the switches shorter. Otherwise plain enums.

Acceptance:
- `flutter analyze` reports no missing switch cases.
- `test/features/transactions/add_transaction_test.dart` and `test/features/accounts/create_account_test.dart` pass, with their assertions updated to the new types only.

### R7. Make the currency validator required in `AddTransaction` (Low)

Requirement:
- Make the account lookup a required constructor argument. If a caller ever needs to skip the check, pass an explicit no-op strategy. Do not add one until a caller needs it.

Acceptance:
- A test in `test/features/transactions/add_transaction_test.dart` shows that a currency mismatch returns `currencyMismatch`. The constructor no longer accepts null.

### R8. Domain event bus (Deferred)

Not implemented now. Revisit when planned payments (`autoRecord`), recurring transactions or budgets need post-write side effects. First try a direct use-case call from the composition root (`app/`). Add a bus only when two or more features must react to the same write. If built, it lives in `app/` or `core/`, and features never import each other's `domain/` for it.

### R9. Consistent `autoDispose` for screen state (Low)

Requirement:
- Decide per provider whether it is screen state. Candidates are `selectedRangeProvider` and `revealedCardsProvider`. Shared providers (settings, repositories, `di.dart`) are not changed.
- Do not change `revealedCardsProvider` until the open question below is answered, since its current comment is about launch, not navigation.
- Note each decision in the PR.

Acceptance (`test/features/today/`, new): leaving and returning to Today resets the selected range to today, and resets revealed cards only if the product decision is "reset". If the decision is "keep", the test asserts that instead.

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
| R1 | Use-case unit tests | new | `test/features/today/get_today_summary_test.dart`, `test/features/assets/get_net_worth_test.dart` |
| R1 | Existing domain tests | exists | `test/features/today/safe_to_spend_test.dart`, `test/features/assets/net_worth_test.dart` |
| R2 | Flow regression vs Dart fold | new | `test/data/transaction_repository_test.dart` |
| R3 | Load ordering, throwing save, first frame | extend | `test/features/settings_store_test.dart` |
| R4 | `watchById` stream | new | `test/data/account_repository_test.dart` |
| R5 | Paging, aggregate totals | new | `test/data/transaction_repository_test.dart`, `test/features/today/` |
| R6 | Error mapping, analyzer exhaustiveness | update | `test/features/transactions/add_transaction_test.dart`, `test/features/accounts/create_account_test.dart` |
| R7 | Currency mismatch with required lookup | update | `test/features/transactions/add_transaction_test.dart` |
| R9 | Provider lifetime | new | `test/features/today/` |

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
