import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

extension OptionsExtension on RequestOptions {}

dynamic _redact(dynamic value) {
  if (value is Map) {
    return value.map((key, item) {
      final name = key.toString().toLowerCase();
      final secret =
          name == 'token' ||
          name == 'authorization' ||
          name.contains('password') ||
          name.contains('secret');
      return MapEntry(key, secret ? '[redacted]' : _redact(item));
    });
  }
  if (value is List) return value.map(_redact).toList();
  final text = value?.toString() ?? '';
  return text.replaceAll(
    RegExp(r'Bearer\s+\S+', caseSensitive: false),
    'Bearer [redacted]',
  );
}

enum _StatusType { succeed, failed }

class DioLogInterceptor extends Interceptor {
  JsonEncoder encoder = const JsonEncoder.withIndent('  ');
  final Logger logger = Logger(printer: PrettyPrinter(methodCount: 0));

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (kDebugMode) {
      logger.i("***|| ${options.method} ${options.uri} ||***"
          "\n param : ${options.queryParameters}"
          "\n token : ${_redact(options.headers['Authorization'])}"
          "\n data : ${_redact(options.data)}");
    }

    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (kDebugMode) {
      _StatusType statusType;
      if (response.statusCode == 200) {
        statusType = _StatusType.succeed;
      } else {
        statusType = _StatusType.failed;
      }

      // Decode JSON data
      dynamic decodedData = response.data;
      if (decodedData is String) {
        try {
          decodedData = jsonDecode(decodedData);
        } on FormatException {
          // Log non-JSON responses without interrupting error handling.
        }
      }

      logger.f(
        "***|| INFO Response Request ${response.requestOptions.uri.path} ${statusType == _StatusType.succeed ? '✊' : ''} ||***"
        "\n Status code: ${response.statusCode}"
        "\n Status message: ${response.statusMessage}"
        "\n Data: ${encoder.convert(_redact(decodedData))}",
      );
    }

    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (kDebugMode) {
      Logger(printer: PrettyPrinter(methodCount: 8)).e(
        "***|| ${err.requestOptions.uri.path} ||***"
        "\n response: ${err.response}"
        "\n message: ${err.message}"
        "\n type: ${err.type}",
        error: err.error,
        stackTrace: err.stackTrace,
      );
    }
    handler.next(err);
  }
}
