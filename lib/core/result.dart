/// Why a use case refused to do something. Presentation maps the code to a
/// localized message; domain code never builds user-facing strings.
enum FailureCode {
  invalidAmount,
  sameAccountTransfer,
  missingDestination,
  currencyMismatch,
  missingName,
}

final class Failure {
  const Failure(this.code);

  final FailureCode code;

  @override
  String toString() => 'Failure($code)';
}

sealed class Result<T> {
  const Result();
}

final class Ok<T> extends Result<T> {
  const Ok(this.value);

  final T value;
}

final class Err<T> extends Result<T> {
  const Err(this.failure);

  final Failure failure;
}
