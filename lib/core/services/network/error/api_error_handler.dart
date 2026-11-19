import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../../../generated/l10n.dart';
import '../../api/status_code.dart';
import 'exceptions.dart';

@injectable
class ApiErrorHandler {
  Never handleDioError(DioException error) {
    final response = error.response;
    if (response != null) {
      return handleDioResponse(response);
    }

    final isTimeout =
        error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.receiveTimeout;
    throw ServerException(
      errors: isTimeout
          ? S.current.error_bad_request
          : S.current.error_internal_server,
      statusCode: response?.statusCode,
    );
  }

  Never handleDioResponse(Response<dynamic> response) {
    final retryHeaders = response.headers['retry-after'];
    throw ServerException.fromApiResponse(
      response.data,
      statusCode: response.statusCode,
      fallbackMessage: _fallbackMessage(response.statusCode),
      retryAfterHeader: retryHeaders != null && retryHeaders.isNotEmpty
          ? retryHeaders.first
          : null,
    );
  }

  // Retained for callers using the existing status/message API.
  Never handleDioErrorByStatusCode(int statusCode, String message) {
    throw ServerException(errors: message, statusCode: statusCode);
  }

  String _fallbackMessage(int? statusCode) {
    switch (statusCode) {
      case StatusCode.badRequest:
        return S.current.error_bad_request;
      case StatusCode.unauthorized:
      case StatusCode.forbidden:
        return S.current.error_unauthorized;
      case StatusCode.notFound:
        return S.current.error_not_found;
      case StatusCode.conflict:
        return S.current.error_conflict;
      case StatusCode.badResponse:
        return S.current.error_bad_response;
      default:
        return S.current.error_internal_server;
    }
  }
}
