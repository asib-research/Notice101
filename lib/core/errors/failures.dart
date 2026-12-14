sealed class Failure {
  const Failure({this.message});

  final String? message;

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

final class ValidationFailure extends Failure {
  const ValidationFailure({super.message});
}

final class StorageFailure extends Failure {
  const StorageFailure({super.message});
}

final class UnknownFailure extends Failure {
  const UnknownFailure({super.message});
}
