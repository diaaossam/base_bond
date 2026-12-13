import 'package:auto_route/auto_route.dart';
import 'package:bond/config/router/app_router.gr.dart';
import 'package:bond/core/services/api/dio_consumer.dart';
import 'package:bond/core/services/api/end_points.dart';
import 'package:bond/core/services/api/status_code.dart';
import 'package:bond/core/services/caching/caching_keys.dart';
import 'package:bond/core/services/caching/common_caching.dart';
import 'package:bond/core/services/network/error/exceptions.dart';
import 'package:bond/core/utils/api_config.dart';
import 'package:bond/core/utils/app_strings.dart';
import 'package:bond/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:bond/features/auth/data/models/response/user_model_helper.dart';
import 'package:bond/features/start/data/models/intro_model.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract class InitRemoteDataSource {
  Future<PageRouteInfo> initUser();

  Future<List<IntroModel>> getIntro();
}

@Injectable(as: InitRemoteDataSource)
class RegisterRemoteDataSourceImpl implements InitRemoteDataSource {
  final DioConsumer dioConsumer;
  final SharedPreferences sharedPreferences;
  final AuthRemoteDataSource remoteDataSource;

  RegisterRemoteDataSourceImpl({
    required this.dioConsumer,
    required this.sharedPreferences,
    required this.remoteDataSource,
  });

  @override
  Future<PageRouteInfo> initUser() async {
    final userToken = sharedPreferences.getString(AppStrings.userToken);
    if (userToken == null || userToken.trim().isEmpty) {
      return const LoginRoute();
    }

    try {
      final response = await remoteDataSource.getUserData().timeout(
        const Duration(seconds: 10),
      );
      UserDataService().setUserData(response);
      CommonCaching.address = response.address;
      return MainLayoutRoute();
    } on ServerException catch (error) {
      if (error.statusCode != StatusCode.unauthorized) rethrow;

      await sharedPreferences.remove(AppStrings.userToken);
      await sharedPreferences.remove(CachingKeys.defaultAddress);
      await sharedPreferences.setBool(AppStrings.isGuest, true);
      UserDataService().clearUserData();
      await ApiConfig().init();
      return const LoginRoute();
    }
  }

  @override
  Future<List<IntroModel>> getIntro() async {
    return await dioConsumer.get(EndPoints.intro).factory((json) {
      return json['data']
          .map<IntroModel>((e) => IntroModel.fromJson(e))
          .toList();
    }).execute();
  }
}
