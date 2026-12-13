import 'package:bond/config/helper/context_helper.dart';
import 'package:bond/config/helper/token_repository.dart';
import 'package:bond/config/router/app_router.dart';
import 'package:bond/config/router/app_router.gr.dart';
import 'package:bond/features/settings/presentation/widgets/settings_helper.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:flutter/material.dart';
import 'package:bond/config/environment/environment_helper.dart' as env;
import '../../utils/api_config.dart';
import '../../utils/app_strings.dart';
import 'api_language_headers.dart';
import 'end_points.dart';

/// Realtime token failures stay inside the socket service.
bool showsGuestDialogFor(RequestOptions options) {
  final path = '${options.path} ${options.uri.path}';
  return !path.contains(EndPoints.realtimeToken);
}

@injectable
class AppInterceptors extends Interceptor {
  bool _guestDialogVisible = false;

  AppInterceptors(TokenRepository tokenDataSource);

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    // Complete the request independently of the dialog's lifetime.
    handler.next(response);
    if (response.statusCode == 401 &&
        showsGuestDialogFor(response.requestOptions)) {
      _showGuestDialog();
    }
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    handler.next(err);
    if (err.response?.statusCode == 401 &&
        showsGuestDialogFor(err.requestOptions)) {
      _showGuestDialog();
    }
  }

  Future<void> _showGuestDialog() async {
    if (_guestDialogVisible) return;
    final messengerContext = NavigationService.navigatorKey.currentContext;
    if (messengerContext == null || !messengerContext.mounted) return;
    if (AppRouterHost.current?.current.name == SplashRoute.name) return;
    // The existing global key belongs to ScaffoldMessenger, above Navigator.
    // Resolve its navigator overlay so showDialog receives a usable context.
    BuildContext? dialogContext;
    void findNavigator(Element element) {
      if (dialogContext != null) return;
      if (element is StatefulElement && element.state is NavigatorState) {
        dialogContext = (element.state as NavigatorState).overlay?.context;
        return;
      }
      element.visitChildElements(findNavigator);
    }

    messengerContext.visitChildElements(findNavigator);
    final context = dialogContext;
    if (context == null || !context.mounted) return;
    _guestDialogVisible = true;
    try {
      await SettingsHelper().showGuestDialog(context);
    } finally {
      _guestDialogVisible = false;
    }
  }

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (ApiConfig.userToken != null) {
      options.headers['Authorization'] = 'Bearer ${ApiConfig.userToken}';
    }
    _applyAcceptLanguage(options);
    options.headers[AppStrings.contentType] = AppStrings.applicationJson;
    options.headers[AppStrings.accept] = AppStrings.applicationJson;
    options.headers[AppStrings.xApiKey] = env.Environment.xApiKey;
    options.headers[AppStrings.version] = AppStrings.versionValue;

    return handler.next(options);
  }

  void _applyAcceptLanguage(RequestOptions options) {
    String? existingKey;
    for (final key in options.headers.keys) {
      if (key.toString().toLowerCase() ==
          AppStrings.acceptLanguage.toLowerCase()) {
        existingKey = key.toString();
        break;
      }
    }
    if (existingKey != null) {
      final value = options.headers[existingKey]?.toString();
      if (value == AppStrings.arabicCode || value == AppStrings.englishCode) {
        return;
      }
      options.headers[existingKey] = ApiLanguageHeaders.current();
      return;
    }
    options.headers[AppStrings.acceptLanguage] = ApiConfig.language?.name;
  }
}
