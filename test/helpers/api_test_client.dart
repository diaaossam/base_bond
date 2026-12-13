import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:bond/config/helper/context_helper.dart';
import 'package:bond/config/helper/token_repository.dart';
import 'package:bond/core/enum/language.dart';
import 'package:bond/core/services/api/app_interceptors.dart';
import 'package:bond/core/services/api/dio_client.dart';
import 'package:bond/core/services/api/dio_consumer.dart';
import 'package:bond/core/services/network/error/api_error_handler.dart';
import 'package:bond/core/utils/api_config.dart';
import 'package:bond/generated/l10n.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

Map<String, dynamic> apiFixtures() =>
    jsonDecode(File('test/fixtures/promotions_api.json').readAsStringSync())
        as Map<String, dynamic>;

Future<void> initializeApiTests() async {
  dotenv.loadFromString(
    envString: 'API_BASE_URL=https://example.test/api/v1/\nX_API=test-key',
  );
  await S.load(const Locale('en'));
}

class ApiTestClient implements HttpClientAdapter {
  final Dio dio = Dio();
  late final DioConsumer consumer;
  int status = 200;
  Object? body = {'data': null};
  DioExceptionType? exceptionType;
  Completer<void>? hold;
  final List<RequestOptions> requests = [];

  ApiTestClient() {
    ApiConfig.userToken = 'test-token';
    ApiConfig.language = Language.english;
    ApiConfig.isGuest = false;
    NavigationService.navigatorKey = GlobalKey<ScaffoldMessengerState>();
    final client = DioClient(
      client: dio,
      apiErrorHandler: ApiErrorHandler(),
      appInterceptors: AppInterceptors(_TokenRepository()),
    );
    dio.httpClientAdapter = this;
    consumer = DioConsumer(client: client);
  }

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final gate = hold;
    if (gate != null) await gate.future;
    if (exceptionType != null) {
      throw DioException(requestOptions: options, type: exceptionType!);
    }
    return ResponseBody.fromString(jsonEncode(body), status);
  }

  @override
  void close({bool force = false}) {}

  void dispose() => dio.close(force: true);
}

class _TokenRepository implements TokenRepository {
  @override
  Future<void> deleteToken() async {}
  @override
  Future<String?> getToken() async => null;
  @override
  Future<bool> hastToken() async => false;
  @override
  Future<void> saveToken(String token) async {}
}
