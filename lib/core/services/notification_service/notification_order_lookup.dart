import 'dart:async';

import 'package:bond/core/enum/order_type.dart';
import 'package:bond/features/orders/data/models/response/prescription_order_model.dart';
import 'package:bond/features/orders/data/repositories/order_repository_impl.dart';

/// Insurance and prescription orders have separate list APIs and share a
/// details screen. Look only in the family named by the push.
Future<({PrescriptionOrderModel? order, bool expired})> findSpecialtyOrder(
  OrderRepositoryImpl repository, {
  required int id,
  required String type,
  required String? preferredStatus,
  required bool Function() isCurrent,
}) async {
  const unavailable = (order: null, expired: false);
  final preferred = OrderType.values
      .where((status) => status.name == preferredStatus)
      .firstOrNull;
  final statuses = [
    if (preferred != null) preferred,
    ...OrderType.values.where((status) => status != preferred),
  ];
  final elapsed = Stopwatch()..start();
  try {
    for (final status in statuses) {
      final seenIds = <num>{};
      for (var page = 1; isCurrent(); page++) {
        final remaining = const Duration(seconds: 20) - elapsed.elapsed;
        if (remaining <= Duration.zero) return unavailable;
        final result = await repository
            .getPrescription(pageKey: page, orderType: status, type: type)
            .timeout(remaining);
        final orders = result.fold((_) => null, (orders) => orders);
        if (orders == null) {
          return (
            order: null,
            expired: result.fold(
              (failure) => failure.statusCode == 401,
              (_) => false,
            ),
          );
        }

        final order = orders.where((order) => order.id == id).firstOrNull;
        if (order != null) return (order: order, expired: false);
        final ids = orders.map((order) => order.id).whereType<num>().toSet();
        if (ids.difference(seenIds).isEmpty) break;
        seenIds.addAll(ids);
      }
    }
  } on TimeoutException {
    return unavailable;
  }
  return unavailable;
}
