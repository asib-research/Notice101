/// Typed failure hierarchy shared by domain and data layers.
/// Pure Dart — no Flutter imports, so domain contracts stay framework-free.
sealed class Failure {
  const Failure({this.message});

  /// Developer-facing detail only — never shown raw in the UI.
  final String? message;

  /// Whether the operation may succeed if retried by the user.
  bool get isRetryable => this is! ParseFailure;
}

final class NetworkFailure extends Failure {
  const NetworkFailure({super.message});
}

final class ServerFailure extends Failure {
  const ServerFailure({super.message, this.statusCode});

  final int? statusCode;
}

final class ParseFailure extends Failure {
  const ParseFailure({super.message});
}

/// Domain-level input validation failure (e.g. empty notice id).
final class ValidationFailure extends Failure {
  const ValidationFailure({super.message});
}

final class StorageFailure extends Failure {
  const StorageFailure({super.message});
}

final class UnknownFailure extends Failure {
  const UnknownFailure({super.message});
}
