import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/features/assets/domain/net_worth.dart';

/// Net worth as a callable use case, so presentation gets it from the
/// composition root like the other use cases.
final class GetNetWorth {
  const GetNetWorth();

  NetWorth call({
    required Money spendable,
    required Money cardDues,
    required Money savings,
    required Money goldValue,
    required Money loansLent,
    required Money loansBorrowed,
  }) => computeNetWorth(
    spendable: spendable,
    cardDues: cardDues,
    savings: savings,
    goldValue: goldValue,
    loansLent: loansLent,
    loansBorrowed: loansBorrowed,
  );
}
