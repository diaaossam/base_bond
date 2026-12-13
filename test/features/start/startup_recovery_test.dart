import 'dart:async';

import 'package:bond/config/router/app_router.gr.dart';
import 'package:bond/core/bloc/helper/base_state.dart';
import 'package:bond/core/services/api/dio_consumer.dart';
import 'package:bond/core/services/caching/caching_keys.dart';
import 'package:bond/core/services/network/error/exceptions.dart';
import 'package:bond/core/utils/api_config.dart';
import 'package:bond/core/utils/app_size.dart';
import 'package:bond/core/utils/app_strings.dart';
import 'package:bond/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:bond/features/auth/data/models/response/user_model.dart';
import 'package:bond/features/auth/data/models/response/user_model_helper.dart';
import 'package:bond/features/settings/data/models/app_settings.dart';
import 'package:bond/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:bond/features/start/data/datasources/init_remote_data_source.dart';
import 'package:bond/features/start/data/repositories/init_repo_impl.dart';
import 'package:bond/features/start/presentation/cubit/start/start_cubit.dart';
import 'package:bond/features/start/presentation/widgets/splash_screen/splash_screen_body.dart';
import 'package:bond/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences preferences;

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      AppStrings.userToken: 'saved-token',
      AppStrings.isGuest: false,
      AppStrings.locale: 'en',
      CachingKeys.defaultAddress: '{}',
    });
    preferences = await SharedPreferences.getInstance();
    await ApiConfig().init();
    addTearDown(UserDataService().clearUserData);
  });

  test('an expired session returns to login and clears saved auth', () async {
    final source = RegisterRemoteDataSourceImpl(
      dioConsumer: _DioConsumer(),
      sharedPreferences: preferences,
      remoteDataSource: _ProfileApi(() async {
        throw ServerException(errors: 'Unauthorized', statusCode: 401);
      }),
    );
    UserDataService().setUserData(UserModel(id: 1));

    expect(await source.initUser(), isA<LoginRoute>());
    expect(preferences.getString(AppStrings.userToken), isNull);
    expect(preferences.getString(CachingKeys.defaultAddress), isNull);
    expect(preferences.getString(AppStrings.locale), 'en');
    expect(UserDataService().getUserData(), isNull);
    expect(ApiConfig.userToken, isNull);
    expect(ApiConfig.isGuest, isTrue);
  });

  testWidgets('a stalled profile request shows retry and preserves auth', (
    tester,
  ) async {
    final pending = Completer<UserModel>();
    final profile = _ProfileApi(() => pending.future);
    final source = RegisterRemoteDataSourceImpl(
      dioConsumer: _DioConsumer(),
      sharedPreferences: preferences,
      remoteDataSource: profile,
    );
    final start = StartCubit(InitRepo(initRemoteDataSource: source));
    addTearDown(start.close);

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [S.delegate],
        home: MultiBlocProvider(
          providers: [
            BlocProvider.value(value: start),
            BlocProvider<SettingsCubit>.value(value: _SettingsCubit()),
          ],
          child: Builder(
            builder: (context) {
              SizeConfig().init(context);
              return const SplashBody();
            },
          ),
        ),
      ),
    );

    await tester.pump(const Duration(seconds: 10));
    expect(find.text('Try again'), findsOneWidget);
    expect(preferences.getString(AppStrings.userToken), 'saved-token');

    await tester.tap(find.text('Try again'));
    await tester.pump();
    expect(profile.requests, 2);
    expect(find.text('Try again'), findsNothing);
    pending.completeError(
      ServerException(errors: 'Unavailable', statusCode: 503),
    );
    await tester.pump();
    expect(find.text('Try again'), findsOneWidget);
  });
}

class _DioConsumer extends Fake implements DioConsumer {}

class _SettingsCubit extends Fake implements SettingsCubit {
  @override
  BaseState<AppSettings> get state => const BaseState();

  @override
  Stream<BaseState<AppSettings>> get stream => const Stream.empty();
}

class _ProfileApi extends Fake implements AuthRemoteDataSource {
  _ProfileApi(this.fetch);

  final Future<UserModel> Function() fetch;
  int requests = 0;

  @override
  Future<UserModel> getUserData() {
    requests++;
    return fetch();
  }
}
