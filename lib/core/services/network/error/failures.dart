import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;
  final int? statusCode;
  final String? domainCode;
  final Map<String, List<String>> validationErrors;
  final Map<String, dynamic> metadata;
  final Duration? retryAfter;
  final bool? rateLimitExceeded;
  final String? correlationId;
  final Object? responseErrors;

  const Failure({
    required this.message,
    this.statusCode,
    this.domainCode,
    this.validationErrors = const {},
    this.metadata = const {},
    this.retryAfter,
    this.rateLimitExceeded,
    this.correlationId,
    this.responseErrors,
  });

  @override
  List<Object?> get props => [
    message,
    statusCode,
    domainCode,
    validationErrors,
    metadata,
    retryAfter,
    rateLimitExceeded,
    correlationId,
    responseErrors,
  ];

  String toMessage() => message;
}

class ServerFailure extends Failure {
  const ServerFailure({
    required String error,
    required int code,
    super.domainCode,
    super.validationErrors,
    super.metadata,
    super.retryAfter,
    super.rateLimitExceeded,
    super.correlationId,
    super.responseErrors,
  }) : super(message: error, statusCode: code);

  String get errorMessage => message;

  int get code => statusCode ?? 0;
}

class ConnectionFailure extends Failure {
  const ConnectionFailure()
    : super(message: 'Check your internet connection', statusCode: null);
}
