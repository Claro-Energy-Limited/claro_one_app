/// The outcome of anything that can fail: a value, or the reason it failed.
///
/// Repositories and services return a [Result] instead of throwing, so a view
/// model must handle the failure (the Flutter team's architecture guide:
/// https://docs.flutter.dev/app-architecture/design-patterns/result).
sealed class Result<T> {
  const new();

  /// A success holding [value].
  const factory ok(T value) = Ok<T>;

  /// A failure holding its cause.
  const factory error(Exception error) = Error<T>;
}

/// A success.
final class Ok<T> extends Result<T> {
  const new(this.value);

  final T value;

  @override
  String toString() => 'Result<$T>.ok($value)';
}

/// A failure. Its cause is never shown to the user as it is: the screen shows a
/// message in the user's language.
final class Error<T> extends Result<T> {
  const new(this.error);

  final Exception error;

  @override
  String toString() => 'Result<$T>.error($error)';
}
