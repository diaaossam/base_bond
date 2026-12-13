import 'dart:async';

import 'package:bond/core/bloc/global_cubit/global_cubit.dart';
import 'package:bond/core/enum/language.dart';
import 'package:bond/core/services/api/app_interceptors.dart';
import 'package:bond/core/services/api/end_points.dart';
import 'package:bond/core/services/language/language_sync.dart';
import 'package:bond/core/utils/api_config.dart';
import 'package:bond/core/utils/app_strings.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/api_test_client.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ApiTestClient client;
  late LanguageSync sync;

  setUp(() async {
    await initializeApiTests();
    SharedPreferences.setMockInitialValues({});
    client = ApiTestClient();
    client.body = {'data': true};
    sync = LanguageSync(client.consumer, await SharedPreferences.getInstance());
    LanguageSync.retryDelay = Duration.zero;
    ApiConfig.userToken = 'test-token';
    ApiConfig.isGuest = false;
    ApiConfig.language = Language.english;
  });

  tearDown(() {
    LanguageSync.retryDelay = const Duration(seconds: 2);
    client.dispose();
  });

  test('auth requests carry the selected language', () async {
    await client.consumer
        .post(EndPoints.verifyLogin)
        .body({'code': '1'})
        .factory((_) => true)
        .execute();
    await client.consumer
        .post(EndPoints.verifyRegister)
        .body({'code': '1'})
        .factory((_) => true)
        .execute();
    await client.consumer
        .post(EndPoints.socialLogin)
        .body({'uid': 'user'})
        .factory((_) => true)
        .execute();

    expect(client.requests.map((request) => request.uri.path), [
      endsWith('/${EndPoints.verifyLogin}'),
      endsWith('/${EndPoints.verifyRegister}'),
      endsWith('/${EndPoints.socialLogin}'),
    ]);
    expect(
      client.requests.map(
        (request) => request.headers[AppStrings.acceptLanguage],
      ),
      ['en', 'en', 'en'],
    );

    ApiConfig.language = Language.arabic;
    await client.consumer
        .post(EndPoints.verifyLogin)
        .headers({'Accept-Language': 'ku'})
        .factory((_) => true)
        .execute();
    expect(
      client.requests.last.headers[AppStrings.acceptLanguage],
      AppStrings.arabicCode,
    );
  });

  test('realtime token failures do not use the guest dialog', () {
    expect(
      showsGuestDialogFor(RequestOptions(path: EndPoints.realtimeToken)),
      isFalse,
    );
    expect(showsGuestDialogFor(RequestOptions(path: EndPoints.orders)), isTrue);
  });

  test('guests do not update the profile language', () async {
    ApiConfig.isGuest = true;
    ApiConfig.userToken = null;
    await sync.synchronize('en');
    expect(client.requests, isEmpty);
  });

  test('an authenticated language change posts the selected code', () async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppStrings.isGuest, false);
    await prefs.setString(AppStrings.userToken, 'test-token');
    final cubit = GlobalCubit(prefs, sync);
    await cubit.changeLanguage(lang: Language.arabic);
    await _until(() => client.requests.isNotEmpty);

    expect(cubit.language, Language.arabic);
    expect(client.requests.single.uri.path, endsWith('/${EndPoints.language}'));
    expect(client.requests.single.data, {'default_lang': 'ar'});
    expect(
      client.requests.single.headers[AppStrings.acceptLanguage],
      AppStrings.arabicCode,
    );
    await _until(() => prefs.getString(LanguageSync.pendingKey) == null);
  });

  test('rapid switching keeps only the latest language', () async {
    client.hold = Completer<void>();
    final first = sync.synchronize('en');
    await _until(() => client.requests.isNotEmpty);
    final second = sync.synchronize('ar');
    await _until(() => client.requests.length == 2);
    client.hold!.complete();
    await Future.wait([first, second]);

    expect(client.requests.map((request) => request.data), [
      {'default_lang': 'en'},
      {'default_lang': 'ar'},
    ]);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(LanguageSync.pendingKey), isNull);
  });

  test('the same language is not posted twice while it is in flight', () async {
    client.hold = Completer<void>();
    final first = sync.synchronize('en');
    await _until(() => client.requests.isNotEmpty);
    final second = sync.synchronize('en');
    await Future<void>.delayed(Duration.zero);
    expect(client.requests, hasLength(1));
    client.hold!.complete();
    await Future.wait([first, second]);
    expect(client.requests, hasLength(1));
  });

  test('a failed sync retries once and can be retried after restart', () async {
    client.status = 500;
    await sync.synchronize('en');
    expect(client.requests, hasLength(2));
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(LanguageSync.pendingKey), 'en');

    client.status = 200;
    client.requests.clear();
    await sync.retryPending();
    expect(client.requests.single.data, {'default_lang': 'en'});
    expect(prefs.getString(LanguageSync.pendingKey), isNull);
  });
}

Future<void> _until(bool Function() ready) async {
  for (var attempt = 0; attempt < 20 && !ready(); attempt++) {
    await Future<void>.delayed(Duration.zero);
  }
  expect(ready(), isTrue);
}
