import 'dart:convert';
import 'dart:io';

import 'package:bond/config/helper/context_helper.dart';
import 'package:bond/config/helper/token_repository.dart';
import 'package:bond/core/enum/language.dart';
import 'package:bond/core/bloc/helper/base_state.dart';
import 'package:bond/core/bloc/helper/either_extensions.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';
import 'package:bond/core/services/api/api_handler_mixin.dart';
import 'package:bond/core/services/api/app_interceptors.dart';
import 'package:bond/core/services/api/dio_client.dart';
import 'package:bond/core/services/api/dio_consumer.dart';
import 'package:bond/core/services/network/error/api_error_handler.dart';
import 'package:bond/core/services/network/error/exceptions.dart';
import 'package:bond/core/services/network/error/failures.dart';
import 'package:bond/core/utils/api_config.dart';
import 'package:bond/core/utils/app_size.dart';
import 'package:bond/generated/l10n.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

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

class _Adapter implements HttpClientAdapter {
  int status = 200;
  String body = '{}';
  Map<String, List<String>> headers = {};
  DioExceptionType? exceptionType;
  int calls = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    calls++;
    if (exceptionType != null) {
      throw DioException(requestOptions: options, type: exceptionType!);
    }
    return ResponseBody.fromString(body, status, headers: headers);
  }

  @override
  void close({bool force = false}) {}
}

class _Repository with ApiHandlerMixin {
  final DioConsumer consumer;
  _Repository(this.consumer);

  Future<Either<Failure, Map<String, dynamic>>> request(String method) =>
      handleApi(() async {
        final result = await consumer
            .request<Map<String, dynamic>>()
            .method(method)
            .path('test')
            .factory((json) => json)
            .execute();
        return result as Map<String, dynamic>;
      });
}

class _LegacyCubit extends Cubit<BaseState<Map<String, dynamic>>>
    with AsyncHandler<Map<String, dynamic>> {
  final _Repository repository;
  Failure? lastFailure;

  _LegacyCubit(this.repository) : super(BaseState.initial());

  Future<void> load() async {
    await handleAsync(
      call: () async {
        final result = await repository.request('POST');
        result.fold((failure) => lastFailure = failure, (_) {});
        return result;
      },
      onSuccess: (data) => data,
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Dio dio;
  late _Adapter adapter;
  late _Repository repository;

  setUpAll(() async {
    dotenv.loadFromString(
      envString: 'API_BASE_URL=https://example.test/\nX_API=test',
    );
    await S.load(const Locale('en'));
  });

  setUp(() {
    ApiConfig.userToken = null;
    ApiConfig.language = Language.english;
    ApiConfig.isGuest = true;
    NavigationService.navigatorKey = GlobalKey<ScaffoldMessengerState>();
    dio = Dio();
    final client = DioClient(
      client: dio,
      apiErrorHandler: ApiErrorHandler(),
      appInterceptors: AppInterceptors(_TokenRepository()),
    );
    // Replace transport only: exercise the real interceptors and request builder.
    adapter = _Adapter();
    dio.httpClientAdapter = adapter;
    repository = _Repository(DioConsumer(client: client));
  });

  tearDown(() => dio.close(force: true));

  Future<Failure> failure({String method = 'POST'}) async {
    final result = await repository
        .request(method)
        .timeout(const Duration(seconds: 2));
    return result.fold(
      (value) => value,
      (_) => throw StateError('Expected Left'),
    );
  }

  for (final method in ['GET', 'POST', 'PUT', 'DELETE']) {
    test('$method preserves successful envelope and factory input', () async {
      final envelope = {
        'ok': true,
        'data': {'total': 240},
        'meta': null,
      };
      adapter.body = jsonEncode(envelope);
      final result = await repository.request(method);
      expect(result.isRight(), isTrue);
      result.fold(
        (_) => fail('Expected Right'),
        (value) => expect(value, envelope),
      );
      expect(dio.options.responseType, ResponseType.plain);
      expect(adapter.calls, 1);
    });

    test('$method preserves structured error through repository', () async {
      adapter.status = 400;
      adapter.body = jsonEncode({
        'message': 'Prices changed',
        'errors': {'code': 'pricing_changed'},
        'correlation_id': 'request-1',
      });
      final value = await failure(method: method);
      expect(value, isA<ServerFailure>());
      expect(value.statusCode, 400);
      expect(value.domainCode, 'pricing_changed');
      expect(value.message, 'Prices changed');
      expect(value.correlationId, 'request-1');
      expect(value.validationErrors, isEmpty);
      expect(adapter.calls, 1);
    });
  }

  test(
    '400 without domain code retains message and legacy accessors',
    () async {
      adapter.status = 400;
      adapter.body = jsonEncode({
        'message': 'Insufficient stock',
        'errors': null,
      });
      final value = await failure() as ServerFailure;
      expect(value.message, 'Insufficient stock');
      expect(value.errorMessage, value.message);
      expect(value.toMessage(), value.message);
      expect(value.code, 400);
      expect(value.domainCode, isNull);
    },
  );

  test('422 retains field validation and unexpected error values', () async {
    adapter.status = 422;
    final errors = {
      'items.0.quantity': ['Must be at least 1'],
      'address_id': 'Address required',
      'unexpected': {'nested': true},
      'mixed': [3, 'A message', null],
    };
    adapter.body = jsonEncode({
      'message': 'Validation failed',
      'errors': errors,
    });
    final value = await failure();
    expect(value.statusCode, 422);
    expect(value.validationErrors, {
      'items.0.quantity': ['Must be at least 1'],
      'address_id': ['Address required'],
      'mixed': ['A message'],
    });
    expect(value.responseErrors, errors);
  });

  test('429 retains body metadata without retrying POST', () async {
    adapter.status = 429;
    adapter.body = jsonEncode({
      'message': 'Try later',
      'meta': {
        'retry_after': 56,
        'rate_limit_exceeded': true,
        'custom': 'kept',
      },
    });
    adapter.headers = {
      'retry-after': ['99'],
    };
    final value = await failure();
    expect(value.statusCode, 429);
    expect(value.message, 'Try later');
    expect(value.retryAfter, const Duration(seconds: 56));
    expect(value.rateLimitExceeded, isTrue);
    expect(value.metadata['custom'], 'kept');
    expect(adapter.calls, 1);
  });

  test('429 falls back to Retry-After seconds header', () async {
    adapter.status = 429;
    adapter.body = jsonEncode({
      'message': 'Try later',
      'meta': {'retry_after': -1},
    });
    adapter.headers = {
      'retry-after': ['12', '13'],
    };
    expect((await failure()).retryAfter, const Duration(seconds: 12));
  });

  test('Retry-After HTTP date and past dates are supported', () {
    final now = DateTime.utc(2026, 11, 13, 12);
    final value = ServerException.fromApiResponse(
      null,
      retryAfterHeader: HttpDate.format(now.add(const Duration(seconds: 20))),
      now: now,
    );
    expect(value.retryAfter, const Duration(seconds: 20));
    expect(
      ServerException.fromApiResponse(
        null,
        retryAfterHeader: HttpDate.format(
          now.subtract(const Duration(seconds: 20)),
        ),
        now: now,
      ).retryAfter,
      Duration.zero,
    );
  });

  for (final status in [401, 404, 500, 503]) {
    test('$status retains backend message and status', () async {
      adapter.status = status;
      adapter.body = jsonEncode({
        'message': 'Backend message $status',
        'errors': {'code': 'generic_code'},
      });
      final value = await failure();
      expect(value.statusCode, status);
      expect(value.message, 'Backend message $status');
      expect(value.domainCode, 'generic_code');
    });
  }

  for (final type in [
    DioExceptionType.connectionTimeout,
    DioExceptionType.sendTimeout,
    DioExceptionType.receiveTimeout,
    DioExceptionType.connectionError,
    DioExceptionType.cancel,
  ]) {
    test('$type becomes an existing ServerFailure', () async {
      adapter.exceptionType = type;
      final value = await failure();
      expect(value, isA<ServerFailure>());
      expect(value.statusCode, 0);
      expect(
        value.message,
        type == DioExceptionType.connectionError ||
                type == DioExceptionType.cancel
            ? S.current.error_internal_server
            : S.current.error_bad_request,
      );
    });
  }

  for (final body in [
    '',
    'null',
    '<html>error</html>',
    '[1,2]',
    '{bad json}',
    '{"message":3,"errors":[1],"meta":false}',
    '{"message":null,"errors":{"code":3},"meta":{"retry_after":{}}}',
  ]) {
    test('malformed error body is safe: $body', () async {
      adapter.status = 400;
      adapter.body = body;
      final value = await failure();
      expect(value.statusCode, 400);
      expect(value.message, S.current.error_bad_request);
    });
  }

  test('null transport payload and malformed success fail safely', () async {
    final exception = ServerException.fromApiResponse(null, statusCode: 500);
    expect(exception.errors, isNotEmpty);
    adapter.body = '{bad json}';
    final value = await failure();
    expect(value.statusCode, 200);
    expect(value.message, S.current.error_bad_response);
  });

  test('direct map, string code, absent errors and invalid retry are safe', () {
    final exception = ServerException.fromApiResponse({
      'message': 'Blocked',
      'errors': 'generic_code',
      'meta': {'retry_after': double.infinity},
    }, retryAfterHeader: 'invalid');
    expect(exception.domainCode, 'generic_code');
    expect(exception.retryAfter, isNull);
    expect(ServerException.fromApiResponse({}).validationErrors, isEmpty);
    expect(
      ServerException.fromApiResponse({'errors': null}).domainCode,
      isNull,
    );
    expect(
      ServerException.fromResponse('"legacy message"', 400).errors,
      'legacy message',
    );
  });

  test(
    'legacy constructors, equality and status/message handler still work',
    () {
      const old = ServerFailure(error: 'Old message', code: 400);
      expect(old, const ServerFailure(error: 'Old message', code: 400));
      expect(old.domainCode, isNull);
      expect(old.validationErrors, isEmpty);
      expect(
        old,
        isNot(
          const ServerFailure(
            error: 'Old message',
            code: 400,
            domainCode: 'new_code',
          ),
        ),
      );
      expect(
        const ConnectionFailure().toMessage(),
        'Check your internet connection',
      );
      expect(
        ServerException(errors: 'Old message', statusCode: 400).toFailure(),
        old,
      );
      expect(
        () => ApiErrorHandler().handleDioErrorByStatusCode(404, 'Not found'),
        throwsA(
          isA<ServerException>().having(
            (e) => e.errors,
            'message',
            'Not found',
          ),
        ),
      );
    },
  );

  test(
    'existing AsyncHandler displays the backend message and receives Failure',
    () async {
      const channel = MethodChannel('PonnamKarthik/fluttertoast');
      final messages = <String>[];
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'showToast') {
          messages.add((call.arguments as Map)['msg'] as String);
        }
        return true;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      adapter.status = 400;
      adapter.body =
          '{"message":"Review the amount","errors":{"code":"pricing_changed"}}';
      final cubit = _LegacyCubit(repository);
      addTearDown(cubit.close);
      await cubit.load();
      expect(cubit.state.isFailure, isTrue);
      expect(messages, ['Review the amount']);
      expect(cubit.lastFailure?.domainCode, 'pricing_changed');
      expect(cubit.lastFailure?.statusCode, 400);
    },
  );

  test('language headers remain unchanged for existing endpoints', () async {
    ApiConfig.language = Language.kurdishSorani;
    String? language;
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          language = options.headers['Accept-Language'] as String?;
          handler.next(options);
        },
      ),
    );
    await repository.request('GET');
    expect(language, 'ku');
  });

  for (final rejectUnauthorized in [false, true]) {
    testWidgets(
      '401 completion and dialog deduplication (rejected: $rejectUnauthorized)',
      (tester) async {
        tester.view.physicalSize = const Size(360, 850);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        SizeConfig.screenWidth = 360;
        SizeConfig.bodyHeight = 750;
        await tester.pumpWidget(
          ScreenUtilInit(
            designSize: const Size(360, 850),
            builder: (context, child) => MaterialApp(
              scaffoldMessengerKey: NavigationService.navigatorKey,
              localizationsDelegates: const [
                S.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              supportedLocales: S.delegate.supportedLocales,
              locale: const Locale('en'),
              home: const Scaffold(body: Text('Home')),
            ),
          ),
        );
        await tester.pumpAndSettle();
        if (rejectUnauthorized) {
          dio.options.validateStatus = (status) => status == 200;
        }
        adapter.status = 401;
        adapter.body = '{"message":"Unauthenticated"}';
        final completed = <Failure>[];
        void send() {
          repository
              .request('POST')
              .then(
                (result) => result.fold(
                  completed.add,
                  (_) => fail('Expected authentication failure'),
                ),
              );
        }

        send();
        send();
        await tester.pumpAndSettle();
        expect(completed, hasLength(2));
        expect(completed.every((value) => value.statusCode == 401), isTrue);
        expect(find.byType(AlertDialog), findsOneWidget);
        await tester.tap(find.text(S.current.back));
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsNothing);
        expect(find.text('Home'), findsOneWidget);
        send();
        await tester.pumpAndSettle();
        expect(completed, hasLength(3));
        expect(find.byType(AlertDialog), findsOneWidget);
        await tester.tap(find.text(S.current.back));
        await tester.pumpAndSettle();
      },
    );
  }
}
