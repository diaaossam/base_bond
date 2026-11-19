import 'dart:convert';
import 'dart:io';

import 'failures.dart';

class ServerException implements Exception {
  final String errors;
  final int? statusCode;
  final String? domainCode;
  final Map<String, List<String>> validationErrors;
  final Map<String, dynamic> metadata;
  final Duration? retryAfter;
  final bool? rateLimitExceeded;
  final String? correlationId;
  final Object? responseErrors;

  ServerException({
    required this.errors,
    this.statusCode,
    this.domainCode,
    this.validationErrors = const {},
    this.metadata = const {},
    this.retryAfter,
    this.rateLimitExceeded,
    this.correlationId,
    this.responseErrors,
  });

  static ServerException fromResponse(String body, [int? statusCode]) =>
      fromApiResponse(body, statusCode: statusCode);

  static ServerException fromApiResponse(
    Object? body, {
    int? statusCode,
    String fallbackMessage = 'Something went wrong',
    String? retryAfterHeader,
    DateTime? now,
  }) {
    Object? decoded = body;
    if (body is String) {
      try {
        decoded = jsonDecode(body);
      } on FormatException {
        decoded = null;
      }
    }

    final json = decoded is Map ? decoded : const {};
    final message = json['message'];
    final responseErrors = json['errors'];
    final rawCode = responseErrors is Map
        ? responseErrors['code']
        : responseErrors;
    final validationErrors = <String, List<String>>{};
    if (responseErrors is Map) {
      for (final entry in responseErrors.entries) {
        if (entry.key is! String || entry.key == 'code') continue;
        final value = entry.value;
        if (value is String) {
          validationErrors[entry.key as String] = [value];
        } else if (value is List) {
          final messages = value.whereType<String>().toList();
          if (messages.isNotEmpty) {
            validationErrors[entry.key as String] = messages;
          }
        }
      }
    }

    final rawMeta = json['meta'];
    final metadata = <String, dynamic>{};
    if (rawMeta is Map) {
      for (final entry in rawMeta.entries) {
        if (entry.key is String) metadata[entry.key as String] = entry.value;
      }
    }

    // Prefer valid body metadata, then the standard Retry-After header.
    final retryAfter =
        _retryDuration(metadata['retry_after'], now) ??
        _retryDuration(retryAfterHeader, now);
    final correlationId = json['correlation_id'];
    return ServerException(
      errors: message is String && message.trim().isNotEmpty
          ? message
          : decoded is String && decoded.trim().isNotEmpty
          ? decoded
          : fallbackMessage,
      statusCode: statusCode,
      domainCode: rawCode is String && rawCode.trim().isNotEmpty
          ? rawCode
          : null,
      validationErrors: Map.unmodifiable(validationErrors),
      metadata: Map.unmodifiable(metadata),
      retryAfter: retryAfter,
      rateLimitExceeded: metadata['rate_limit_exceeded'] is bool
          ? metadata['rate_limit_exceeded'] as bool
          : null,
      correlationId: correlationId is String ? correlationId : null,
      responseErrors: responseErrors,
    );
  }

  static Duration? _retryDuration(Object? value, DateTime? now) {
    final seconds = value is num
        ? value.toDouble()
        : value is String
        ? double.tryParse(value)
        : null;
    if (seconds != null && seconds.isFinite && seconds >= 0) {
      // Ignore values outside a representable Duration.
      final milliseconds = seconds * 1000;
      if (milliseconds < 9223372036854775807) {
        return Duration(milliseconds: milliseconds.ceil());
      }
      return null;
    }
    if (value is String) {
      try {
        final delay = HttpDate.parse(value).difference(now ?? DateTime.now());
        return delay.isNegative ? Duration.zero : delay;
      } on HttpException {
        return null;
      }
    }
    return null;
  }

  Failure toFailure() => ServerFailure(
    error: errors,
    code: statusCode ?? 0,
    domainCode: domainCode,
    validationErrors: validationErrors,
    metadata: metadata,
    retryAfter: retryAfter,
    rateLimitExceeded: rateLimitExceeded,
    correlationId: correlationId,
    responseErrors: responseErrors,
  );
}
