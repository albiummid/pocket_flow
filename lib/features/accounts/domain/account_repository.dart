import 'package:pocket_flow/features/accounts/domain/account.dart';

abstract interface class AccountRepository {
  Stream<List<Account>> watchAll();

  /// Live view of one account; emits null if it does not exist.
  Stream<Account?> watchById(String id);

  Future<Account?> byId(String id);

  Future<void> upsert(Account account);

  Future<void> setArchived(String id, {required bool archived});
}
