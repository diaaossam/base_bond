import 'package:bond/core/enum/order_type.dart';
import 'package:bond/core/services/network/error/failures.dart';
import 'package:bond/core/services/notification_service/notification_order_lookup.dart';
import 'package:bond/core/utils/app_strings.dart';
import 'package:bond/features/orders/data/models/response/prescription_order_model.dart';
import 'package:bond/features/orders/data/repositories/order_repository_impl.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final family in [AppStrings.insurance, AppStrings.prescription]) {
    test(
      'finds the correct $family order by paging its existing API',
      () async {
        final order = PrescriptionOrderModel(id: 15);
        final repository = _Orders(
          (request) => Right(
            request.$3 == 1 ? [PrescriptionOrderModel(id: 3)] : [order],
          ),
        );
        final result = await findSpecialtyOrder(
          repository,
          id: 15,
          type: family,
          preferredStatus: 'delivered',
          isCurrent: () => true,
        );
        expect(result.order, same(order));
        expect(result.expired, isFalse);
        expect(repository.requests, [
          (family, OrderType.delivered, 1),
          (family, OrderType.delivered, 2),
        ]);
      },
    );
  }

  test('checks other statuses when the push status is stale', () async {
    final order = PrescriptionOrderModel(id: 15);
    final repository = _Orders(
      (request) => Right(request.$2 == OrderType.pending ? [order] : []),
    );
    final result = await findSpecialtyOrder(
      repository,
      id: 15,
      type: AppStrings.insurance,
      preferredStatus: 'delivered',
      isCurrent: () => true,
    );
    expect(result.order, same(order));
    expect(repository.requests.map((request) => request.$2), [
      OrderType.delivered,
      OrderType.pending,
    ]);
  });

  test(
    'stops pagination when the server repeats pages for a missing order',
    () async {
      final repository = _Orders((_) => Right([PrescriptionOrderModel(id: 3)]));
      final result = await findSpecialtyOrder(
        repository,
        id: 15,
        type: AppStrings.prescription,
        preferredStatus: null,
        isCurrent: () => true,
      );
      expect(result.order, isNull);
      expect(repository.requests, hasLength(OrderType.values.length * 2));
    },
  );

  test('returns an expired session without searching other statuses', () async {
    final repository = _Orders(
      (_) => const Left(ServerFailure(error: 'Unauthorized', code: 401)),
    );
    final result = await findSpecialtyOrder(
      repository,
      id: 15,
      type: AppStrings.insurance,
      preferredStatus: null,
      isCurrent: () => true,
    );
    expect(result.expired, isTrue);
    expect(repository.requests, hasLength(1));
  });
}

typedef _Request = (String, OrderType, int);

class _Orders implements OrderRepositoryImpl {
  _Orders(this.respond);
  final Either<Failure, List<PrescriptionOrderModel>> Function(_Request)
  respond;
  final requests = <_Request>[];

  @override
  Future<Either<Failure, List<PrescriptionOrderModel>>> getPrescription({
    required int pageKey,
    required OrderType orderType,
    required String type,
  }) async {
    final request = (type, orderType, pageKey);
    requests.add(request);
    return respond(request);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
