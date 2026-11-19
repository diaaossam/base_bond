import 'package:bond/config/helper/context_helper.dart';
import 'package:bond/config/helper/token_repository.dart';
import 'package:bond/features/settings/presentation/widgets/settings_helper.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:flutter/material.dart';
import 'package:bond/config/environment/environment_helper.dart' as env;
import '../../utils/api_config.dart';
import '../../utils/app_strings.dart';

@injectable
class AppInterceptors extends Interceptor {
  bool _guestDialogVisible = false;

  AppInterceptors(TokenRepository tokenDataSource);

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    // Complete the request independently of the dialog's lifetime.
    handler.next(response);
    if (response.statusCode == 401) {
      _showGuestDialog();
    }
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    handler.next(err);
    if (err.response?.statusCode == 401) {
      _showGuestDialog();
    }
  }

  Future<void> _showGuestDialog() async {
    if (_guestDialogVisible) return;
    final messengerContext = NavigationService.navigatorKey.currentContext;
    if (messengerContext == null || !messengerContext.mounted) return;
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
    final hasLanguageHeader = options.headers.keys.any(
      (key) => key.toLowerCase() == AppStrings.acceptLanguage.toLowerCase(),
    );
    if (!hasLanguageHeader) {
      options.headers[AppStrings.acceptLanguage] = ApiConfig.language?.name;
    }
    options.headers[AppStrings.contentType] = AppStrings.applicationJson;
    options.headers[AppStrings.accept] = AppStrings.applicationJson;
    options.headers[AppStrings.xApiKey] = env.Environment.xApiKey;
    options.headers[AppStrings.version] = AppStrings.versionValue;

    return handler.next(options);
  }
}
