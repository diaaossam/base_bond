import 'dart:async';
import 'package:bond/core/global_models/paginated_response.dart';
import 'package:bond/core/global_models/pagination_params.dart';
import 'package:bond/core/services/network/error/failures.dart';
import 'package:bond/features/product/data/models/response/product_model.dart';
import 'package:bond/features/promotions/data/datasources/promotions_remote_data_source.dart';
import 'package:bond/features/promotions/data/models/request/promotion_params.dart';
import 'package:bond/features/promotions/data/models/response/bundle_model.dart';
import 'package:bond/features/promotions/data/models/response/promotion_model.dart';
import 'package:bond/features/promotions/data/repositories/promotions_repository_impl.dart';
import 'package:bond/features/promotions/presentation/cubit/discovery_list_cubit.dart';
import 'package:bond/features/promotions/presentation/cubit/discovery_details_cubit.dart';
import 'package:bond/features/promotions/presentation/widgets/promotion_products_section.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';

class DiscoveryRemote extends PromotionsRemoteDataSource {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class DiscoveryRepository extends PromotionsRepositoryImpl {
  DiscoveryRepository() : super(promotionsRemoteDataSource: DiscoveryRemote());
  final List<PromotionParams> offerCalls = [];
  final List<PaginationParams> bundleCalls = [];
  final List<(num, PromotionProductsParams)> productCalls = [];
  final List<num> promotionCalls = [];
  final List<num> bundleDetailCalls = [];
  Future<Either<Failure, PaginatedResponse<PromotionModel>>> Function(
    PromotionParams,
  )?
  offers;
  Future<Either<Failure, PaginatedResponse<BundleModel>>> Function(
    PaginationParams,
  )?
  bundles;
  Future<Either<Failure, PaginatedResponse<ProductModel>>> Function(
    num,
    PromotionProductsParams,
  )?
  products;
  Future<Either<Failure, PromotionModel?>> Function(num)? promotion;
  Future<Either<Failure, BundleModel?>> Function(num)? bundle;
  @override
  Future<Either<Failure, PaginatedResponse<PromotionModel>>> getPromotions({
    PromotionParams params = const PromotionParams(),
  }) {
    offerCalls.add(params);
    return offers?.call(params) ??
        Future.value(
          Right(
            PaginatedResponse(data: [offer()], pageNumber: 0, totalPages: 1),
          ),
        );
  }

  @override
  Future<Either<Failure, PaginatedResponse<BundleModel>>> getBundles({
    PaginationParams params = const PaginationParams(),
  }) {
    bundleCalls.add(params);
    return bundles?.call(params) ??
        Future.value(
          Right(
            PaginatedResponse(
              data: [bundleFixture()],
              pageNumber: 0,
              totalPages: 1,
            ),
          ),
        );
  }

  @override
  Future<Either<Failure, PaginatedResponse<ProductModel>>>
  getPromotionProducts({
    required num id,
    PromotionProductsParams params = const PromotionProductsParams(),
  }) {
    productCalls.add((id, params));
    return products?.call(id, params) ??
        Future.value(
          const Right(
            PaginatedResponse(data: [], pageNumber: 0, totalPages: 1),
          ),
        );
  }

  @override
  Future<Either<Failure, PromotionModel?>> getPromotionDetails({
    required num id,
  }) {
    promotionCalls.add(id);
    return promotion?.call(id) ?? Future.value(Right(offer(id: id)));
  }

  @override
  Future<Either<Failure, BundleModel?>> getBundleDetails({required num id}) {
    bundleDetailCalls.add(id);
    return bundle?.call(id) ?? Future.value(Right(bundleFixture(id: id)));
  }
}

PromotionModel offer({
  num id = 1,
  String type = 'buy_x_get_y',
  bool? same = false,
}) => PromotionModel(
  id: id,
  type: type,
  title: 'Backend offer عرض خاص',
  description: 'Backend description',
  rule: 'Buy 2 get 1',
  buyQuantity: 2,
  getQuantity: 1,
  getSameAsBuy: same,
);
BundleModel bundleFixture({
  num id = 8,
  num availability = 5,
}) => BundleModel.fromJson({
  'id': id,
  'title': 'Backend bundle باقة',
  'description': 'Bundle description',
  'price': 75.25,
  'original_total': 100,
  'savings_amount': 24.75,
  'savings_percentage': 24.75,
  'available_units': availability,
  'components': [
    {'product_id': 1, 'title': 'Product A', 'quantity': 1, 'unit_price': 40},
    {'product_id': 2, 'title': 'Product B', 'quantity': 2, 'unit_price': 30},
  ],
});

void main() {
  late DiscoveryRepository repository;
  setUp(() => repository = DiscoveryRepository());
  test(
    'offers loading, empty, error and retry retain structured failures',
    () async {
      final cubit = OffersCubit(repository);
      addTearDown(cubit.close);
      final pending =
          Completer<Either<Failure, PaginatedResponse<PromotionModel>>>();
      repository.offers = (_) => pending.future;
      final load = cubit.refresh();
      expect(cubit.state.isLoading, isTrue);
      pending.complete(
        const Left(ServerFailure(error: 'Raw exception', code: 400)),
      );
      await load;
      expect(cubit.state.isFailure, isTrue);
      repository.offers = (_) async => const Right(
        PaginatedResponse(data: [], pageNumber: 0, totalPages: 1),
      );
      await cubit.refresh();
      expect(cubit.state.data!.items, isEmpty);
      expect(cubit.state.isSuccess, isTrue);
    },
  );
  for (final type in promotionFilterTypes) {
    test(
      'filter $type uses existing request type and suppresses duplicate selection',
      () async {
        final cubit = OffersCubit(repository);
        addTearDown(cubit.close);
        await cubit.filter(type);
        await cubit.filter(type);
        expect(repository.offerCalls.single.type, type);
        expect(repository.offerCalls.single.page, isNull);
        expect(() => cubit.filter('bundle'), throwsArgumentError);
      },
    );
  }
  test('old filter response cannot overwrite new selection', () async {
    final pending =
        Completer<Either<Failure, PaginatedResponse<PromotionModel>>>();
    repository.offers = (params) => params.type == null
        ? pending.future
        : Future.value(
            Right(
              PaginatedResponse(
                data: [offer(id: 2)],
                pageNumber: 0,
                totalPages: 1,
              ),
            ),
          );
    final cubit = OffersCubit(repository);
    addTearDown(cubit.close);
    final old = cubit.refresh();
    await cubit.filter('direct_discount');
    pending.complete(
      Right(
        PaginatedResponse(data: [offer(id: 1)], pageNumber: 0, totalPages: 1),
      ),
    );
    await old;
    expect(cubit.state.data!.items.single.id, 2);
  });
  test(
    'unknown request page indexing blocks additional network calls',
    () async {
      repository.offers = (_) async => Right(
        PaginatedResponse(data: [offer()], pageNumber: 0, totalPages: 3),
      );
      final cubit = OffersCubit(repository);
      addTearDown(cubit.close);
      await cubit.refresh();
      await cubit.loadMore();
      await cubit.loadMore();
      expect(repository.offerCalls, hasLength(1));
      expect(cubit.state.data!.paginationBlocked, isTrue);
    },
  );
  test(
    'a confirmed page mapping is retained for subsequent UI load-more actions',
    () async {
      repository.offers = (params) async {
        final responsePage = params.page == null ? 0 : params.page! - 1;
        return Right(
          PaginatedResponse(
            data: [offer(id: responsePage + 1)],
            pageNumber: responsePage,
            totalPages: 3,
          ),
        );
      };
      final cubit = OffersCubit(repository);
      addTearDown(cubit.close);
      await cubit.refresh();
      await cubit.loadMore(confirmedRequestBase: 1);
      await cubit.loadMore();
      expect(repository.offerCalls.map((p) => p.page), [null, 2, 3]);
      expect(cubit.state.data!.items.map((p) => p.id), [1, 2, 3]);
    },
  );

  for (final base in [0, 1]) {
    test(
      'confirmed request base $base advances and deduplicates overlapping pages',
      () async {
        repository.offers = (params) async => Right(
          params.page == null
              ? PaginatedResponse(
                  data: [offer()],
                  pageNumber: 0,
                  totalPages: 2,
                  totalDataCount: 2,
                )
              : PaginatedResponse(
                  data: [offer(), offer(id: 2)],
                  pageNumber: 1,
                  totalPages: 2,
                  totalDataCount: 2,
                ),
        );
        final cubit = OffersCubit(repository);
        addTearDown(cubit.close);
        await cubit.refresh();
        await cubit.loadMore(confirmedRequestBase: base);
        expect(repository.offerCalls.last.page, 1 + base);
        expect(cubit.state.data!.items.map((p) => p.id), [1, 2]);
        expect(cubit.state.data!.hasMore, isFalse);
        await cubit.loadMore(confirmedRequestBase: base);
        expect(repository.offerCalls, hasLength(2));
      },
    );
  }
  test(
    'repeated or skipped response page is refused without losing prior data',
    () async {
      repository.offers = (_) async => Right(
        PaginatedResponse(data: [offer()], pageNumber: 0, totalPages: 3),
      );
      final cubit = OffersCubit(repository);
      addTearDown(cubit.close);
      await cubit.refresh();
      await cubit.loadMore(confirmedRequestBase: 0);
      expect(cubit.state.data!.items, hasLength(1));
      expect(cubit.state.data!.pageNumber, 0);
      expect(cubit.state.data!.paginationBlocked, isTrue);
    },
  );
  test(
    'pagination loading prevents duplicate requests and failure preserves data for retry',
    () async {
      final pending =
          Completer<Either<Failure, PaginatedResponse<PromotionModel>>>();
      repository.offers = (params) => params.page == null
          ? Future.value(
              Right(
                PaginatedResponse(
                  data: [offer()],
                  pageNumber: 0,
                  totalPages: 2,
                ),
              ),
            )
          : pending.future;
      final cubit = OffersCubit(repository);
      addTearDown(cubit.close);
      await cubit.refresh();
      final more = cubit.loadMore(confirmedRequestBase: 1);
      expect(cubit.state.data!.loadingMore, isTrue);
      await cubit.loadMore(confirmedRequestBase: 1);
      expect(repository.offerCalls, hasLength(2));
      pending.complete(const Left(ServerFailure(error: 'Offline', code: 0)));
      await more;
      expect(cubit.state.data!.items, hasLength(1));
      expect(cubit.state.data!.pageFailure, isNotNull);
      repository.offers = (_) async => Right(
        PaginatedResponse(data: [offer(id: 2)], pageNumber: 1, totalPages: 2),
      );
      await cubit.loadMore(confirmedRequestBase: 1);
      expect(repository.offerCalls.last.page, 2);
      expect(cubit.state.data!.items, hasLength(2));
    },
  );
  test('refresh invalidates an in-flight additional page', () async {
    final pending =
        Completer<Either<Failure, PaginatedResponse<PromotionModel>>>();
    repository.offers = (params) => params.page == null
        ? Future.value(
            Right(
              PaginatedResponse(data: [offer()], pageNumber: 0, totalPages: 2),
            ),
          )
        : pending.future;
    final cubit = OffersCubit(repository);
    addTearDown(cubit.close);
    await cubit.refresh();
    final more = cubit.loadMore(confirmedRequestBase: 0);
    await cubit.refresh();
    pending.complete(
      Right(
        PaginatedResponse(data: [offer(id: 2)], pageNumber: 1, totalPages: 2),
      ),
    );
    await more;
    expect(cubit.state.data!.items.single.id, 1);
  });
  test(
    'bundles loading, empty and backend values use Phase 3 repository',
    () async {
      final cubit = BundlesCubit(repository);
      addTearDown(cubit.close);
      await cubit.refresh();
      expect(cubit.state.data!.items.single.price, 75.25);
      expect(repository.bundleCalls.single.page, isNull);
      repository.bundles = (_) async =>
          const Right(PaginatedResponse(data: []));
      await cubit.refresh();
      expect(cubit.state.data!.items, isEmpty);
    },
  );
  for (final role in [null, 'buy', 'get', 'discount']) {
    test(
      'products role $role is passed unchanged and duplicate select is suppressed',
      () async {
        final cubit = PromotionProductsCubit(repository);
        addTearDown(cubit.close);
        await cubit.select(4, role);
        await cubit.select(4, role);
        expect(repository.productCalls.single.$1, 4);
        expect(repository.productCalls.single.$2.role, role);
      },
    );
  }
  test('role selection respects same-as-buy and does not invent rewards', () {
    expect(promotionProductRoles(offer(same: true)), ['buy']);
    expect(promotionProductRoles(offer(same: null)), ['buy']);
    expect(promotionProductRoles(offer(same: false)), ['buy', 'get']);
    expect(promotionProductRoles(offer(type: 'direct_discount')), ['discount']);
    expect(promotionProductRoles(offer(type: 'spend_x_get_y', same: null)), [
      null,
    ]);
  });
  for (final code in [400, 404, 422, 500]) {
    test('promotion detail failure $code and explicit retry', () async {
      repository.promotion = (_) async =>
          Left(ServerFailure(error: 'Backend detail', code: code));
      final cubit = PromotionDetailsCubit(repository);
      addTearDown(cubit.close);
      await cubit.load(1);
      expect(cubit.state.isFailure, isTrue);
      await cubit.load(1);
      expect(repository.promotionCalls, hasLength(1));
      repository.promotion = (_) async => Right(offer());
      await cubit.load(1, refresh: true);
      expect(cubit.state.data!.id, 1);
    });
  }
  test('null details and bundle component parsing remain safe', () async {
    repository.promotion = (_) async => const Right(null);
    final promotion = PromotionDetailsCubit(repository);
    final bundle = BundleDetailsCubit(repository);
    addTearDown(promotion.close);
    addTearDown(bundle.close);
    await promotion.load(1);
    expect(promotion.state.data, isNull);
    await bundle.load(8);
    expect(bundle.state.data!.components.map((p) => p.quantity), [1, 2]);
  });
}
