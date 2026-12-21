import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:bond/config/dependencies/injectable_dependencies.dart';
import 'package:bond/config/router/app_router.dart';
import 'package:bond/config/router/app_router.gr.dart';
import 'package:bond/core/extensions/app_localizations_extension.dart';
import 'package:bond/core/utils/api_config.dart';
import 'package:bond/core/utils/app_strings.dart';
import 'package:bond/features/chat/data/models/response/ticket_model.dart';
import 'package:bond/features/main/presentation/widget/home/banner/banner_navigation.dart';
import 'package:bond/features/notifications/data/models/notification_model.dart';
import 'package:bond/features/orders/data/repositories/order_repository_impl.dart';
import 'package:flutter/material.dart';

import 'notification_destination.dart';
import 'notification_order_lookup.dart';
import 'notification_payload.dart';

typedef NotificationSession = ({bool inApp, String? token});

enum NotificationOpenResult { handled, deferred, sessionExpired }

class NotificationNavigation {
  NotificationNavigation({
    required this.session,
    required this.open,
    required this.requestLogin,
    required this.schedule,
  });

  static final instance = NotificationNavigation(
    session: _appSession,
    open: _openInApp,
    requestLogin: () {
      final router = AppRouterHost.current;
      if (router != null) _push(router, const LoginRoute());
    },
    schedule: _scheduleFrame,
  );

  final NotificationSession? Function() session;
  final Future<NotificationOpenResult> Function(
    NotificationDestination destination,
    bool Function() isCurrent,
  )
  open;
  final VoidCallback requestLogin;
  final void Function(VoidCallback) schedule;

  final _seen = <String>{};
  _PendingTap? _pending;
  _PendingTap? _opening;
  Object? _lastDestination;
  DateTime? _lastOpenedAt;
  bool _scheduled = false;

  void onPushTap(Map<dynamic, dynamic> data, {String? messageId}) {
    final recordId = notificationRecordId(data['notification_id']);
    _enqueue(
      NotificationDestination.resolve(data),
      recordId != null
          ? 'notification:$recordId'
          : messageId != null && messageId.isNotEmpty
          ? 'fcm:$messageId'
          : null,
    );
  }

  void onDatabaseTap(NotificationModel notification) {
    _enqueue(
      NotificationDestination.resolve(
        notification.toJson(),
        fromDatabase: true,
      ),
      null,
    );
  }

  void _enqueue(NotificationDestination? destination, String? eventId) {
    if (destination == null) return;
    if (eventId != null) {
      if (!_seen.add(eventId)) return;
      if (_seen.length > 128) _seen.remove(_seen.first);
    }
    final key = destination.key;
    if (_pending?.destination.key == key || _opening?.destination.key == key) {
      return;
    }
    final lastOpened = _lastOpenedAt;
    if (_lastDestination == key &&
        lastOpened != null &&
        DateTime.now().difference(lastOpened) < const Duration(seconds: 1)) {
      return;
    }
    _pending = _PendingTap(destination);
    scheduleFlush();
  }

  void scheduleFlush() {
    if (_scheduled || _pending == null) return;
    _scheduled = true;
    schedule(() {
      _scheduled = false;
      unawaited(flush());
    });
  }

  Future<void> flush() async {
    final tap = _pending;
    final current = session();
    if (tap == null || _opening != null || current == null) return;
    if (!current.inApp) return;
    if (tap.destination.requiresLogin && current.token == null) {
      if (tap.loginRequested) return;
      tap.loginRequested = true;
      requestLogin();
      return;
    }
    if (tap.expiredToken != null && tap.expiredToken == current.token) return;

    _pending = null;
    _opening = tap;
    bool isCurrent() =>
        identical(_opening, tap) && _pending == null && session() == current;
    try {
      final result = await open(tap.destination, isCurrent);
      if (result == NotificationOpenResult.sessionExpired) {
        tap.expiredToken = current.token;
        tap.loginRequested = true; // The API interceptor presents re-login.
        _pending ??= tap;
      } else if (result == NotificationOpenResult.deferred) {
        _pending ??= tap;
      } else {
        _lastDestination = tap.destination.key;
        _lastOpenedAt = DateTime.now();
      }
    } catch (error, stack) {
      debugPrint(
        'Notification navigation failed: ${error.runtimeType}\n$stack',
      );
    } finally {
      _opening = null;
      scheduleFlush();
    }
  }
}

class _PendingTap {
  _PendingTap(this.destination);

  final NotificationDestination destination;
  bool loginRequested = false;
  String? expiredToken;
}

void _scheduleFrame(VoidCallback callback) {
  final binding = WidgetsBinding.instance;
  binding.addPostFrameCallback((_) => callback());
  binding.ensureVisualUpdate();
}

NotificationSession? _appSession() {
  final router = AppRouterHost.current;
  if (WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed ||
      router == null ||
      router.navigatorKey.currentState?.mounted != true ||
      router.stackData.isEmpty ||
      router.current.name == SplashRoute.name) {
    return null;
  }

  // Login and OTP can be pushed on top of an existing guest session.
  final name = router.current.name;
  final inApp =
      router.stackData.any((route) => route.name == MainLayoutRoute.name) &&
      !const {
        LoginRoute.name,
        RegisterRoute.name,
        OtpRoute.name,
        ForgotPasswordRoute.name,
        ResetPasswordRoute.name,
      }.contains(name);
  return (
    inApp: inApp,
    token: ApiConfig.isGuest == false
        ? notificationText(ApiConfig.userToken)
        : null,
  );
}

Future<NotificationOpenResult> _openInApp(
  NotificationDestination destination,
  bool Function() isCurrent,
) async {
  final router = AppRouterHost.current;
  final context = router?.navigatorKey.currentContext;
  final strings = context?.localizationsMaybe;
  if (router == null || strings == null) return NotificationOpenResult.handled;

  final id = destination.id;
  final args = router.current.args;
  final kind = destination.kind;
  switch (kind) {
    case NotificationDestinationKind.banner:
      final link = destination.link!;
      if (link.uri != null) {
        await openExternalBannerUrl(link.uri);
      } else {
        final route = link.route(
          productsTitle: strings.products,
          brandTitle: strings.brand,
        );
        if (route != null && !_sameCatalogPage(route, router.current)) {
          _push(router, route);
        }
      }
    case NotificationDestinationKind.ticket:
      if (args is! ChatMessagesRouteArgs || args.ticketModel.id != id) {
        _push(router, ChatMessagesRoute(ticketModel: TicketModel(id: id)));
      }
    case NotificationDestinationKind.orderLists:
      if (router.topRoute.name != SettingsRoute.name) {
        // Settings links to the three existing order lists.
        unawaited(
          router.navigate(
            MainLayoutRoute(children: [const SettingsRoute()]),
            onFailure: _onFailure,
          ),
        );
      }
    case NotificationDestinationKind.order:
      if (args is OrderDetailsRouteArgs && args.order.id == id) break;
      final result = await sl<OrderRepositoryImpl>().getOrderDetails(id: id!);
      if (!identical(router, AppRouterHost.current) || !isCurrent()) {
        return NotificationOpenResult.deferred;
      }
      if (result.fold((failure) => failure.statusCode == 401, (_) => false)) {
        return NotificationOpenResult.sessionExpired;
      }
      final order = result.fold((_) => null, (order) => order);
      if (order?.id == id) {
        _push(router, OrderDetailsRoute(order: order!));
      } else {
        _showUnavailable(router, strings.somethingWentWrong);
      }
    case NotificationDestinationKind.insuranceOrder:
    case NotificationDestinationKind.prescriptionOrder:
      final type = kind == NotificationDestinationKind.insuranceOrder
          ? AppStrings.insurance
          : AppStrings.prescription;
      if (args is PrescriptionOrderDetailsRouteArgs &&
          args.order.id == id &&
          _specialtyTypes[args.order] == type) {
        break;
      }
      bool stillReady() =>
          identical(router, AppRouterHost.current) && isCurrent();
      final result = await findSpecialtyOrder(
        sl<OrderRepositoryImpl>(),
        id: id!,
        type: type,
        preferredStatus: destination.status,
        isCurrent: stillReady,
      );
      if (!stillReady()) return NotificationOpenResult.deferred;
      if (result.expired) return NotificationOpenResult.sessionExpired;
      final order = result.order;
      if (order != null) {
        _specialtyTypes[order] = type;
        _push(router, PrescriptionOrderDetailsRoute(order: order));
      } else {
        _showUnavailable(router, strings.somethingWentWrong);
      }
  }
  return NotificationOpenResult.handled;
}

// The shared details screen takes the order model for either family.
final _specialtyTypes = Expando<String>();

bool _sameCatalogPage(PageRouteInfo route, RouteData current) {
  if (route.routeName != current.name) return false;
  return switch ((route.args, current.args)) {
    (ProductDetailsRouteArgs a, ProductDetailsRouteArgs b) =>
      a.product.id == b.product.id,
    (CategoriesDetailsRouteArgs a, CategoriesDetailsRouteArgs b) =>
      a.category.id == b.category.id,
    (AllProductsRouteArgs a, AllProductsRouteArgs b) =>
      a.fromHome == b.fromHome && a.initialParams == b.initialParams,
    _ => route.args == null && current.args == null,
  };
}

void _showUnavailable(AppRouter router, String message) {
  final context = router.navigatorKey.currentContext;
  if (context != null) {
    ScaffoldMessenger.maybeOf(
      context,
    )?.showSnackBar(SnackBar(content: Text(message)));
  }
}

void _onFailure(NavigationFailure failure) {
  debugPrint('Notification route unavailable: ${failure.runtimeType}');
}

void _push(AppRouter router, PageRouteInfo route) {
  unawaited(router.push<void>(route, onFailure: _onFailure));
}
