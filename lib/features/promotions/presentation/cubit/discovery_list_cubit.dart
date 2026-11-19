import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/bloc/helper/base_state.dart';
import '../../../../core/global_models/paginated_response.dart';
import '../../../../core/global_models/pagination_params.dart';
import '../../../../core/services/network/error/failures.dart';
import '../../../product/data/models/response/product_model.dart';
import '../../data/models/request/promotion_params.dart';
import '../../data/models/response/bundle_model.dart';
import '../../data/models/response/promotion_model.dart';
import '../../data/repositories/promotions_repository_impl.dart';

class DiscoveryListData<T> extends Equatable {
  final List<T> items;
  final int? pageNumber;
  final int? totalPages;
  final int? totalDataCount;
  final bool loadingMore;
  final bool paginationBlocked;
  final Failure? pageFailure;
  const DiscoveryListData({
    this.items = const [],
    this.pageNumber,
    this.totalPages,
    this.totalDataCount,
    this.loadingMore = false,
    this.paginationBlocked = false,
    this.pageFailure,
  });
  bool get hasMore =>
      pageNumber != null && totalPages != null && pageNumber! + 1 < totalPages!;
  @override
  List<Object?> get props => [
    items,
    pageNumber,
    totalPages,
    totalDataCount,
    loadingMore,
    paginationBlocked,
    pageFailure,
  ];
}

/// Reuses Phase 3 envelopes; no network retry/toast side effects.
abstract class DiscoveryListCubit<T>
    extends Cubit<BaseState<DiscoveryListData<T>>> {
  DiscoveryListCubit() : super(BaseState.initial(data: DiscoveryListData<T>()));
  int _revision = 0;
  int? _confirmedRequestBase;
  Future<Either<Failure, PaginatedResponse<T>>> fetch(int? page);
  Object? itemId(T item);
  bool get _busy => state.isLoading || state.data!.loadingMore;

  Future<void> refresh() => _load(refresh: true);

  Future<void> loadMore({int? confirmedRequestBase}) async {
    if (_busy || !state.data!.hasMore) return;
    final base = confirmedRequestBase ?? _confirmedRequestBase;
    if (base == null) {
      final d = state.data!;
      emit(
        BaseState.success(
          data: DiscoveryListData<T>(
            items: d.items,
            pageNumber: d.pageNumber,
            totalPages: d.totalPages,
            totalDataCount: d.totalDataCount,
            paginationBlocked: true,
          ),
        ),
      );
      return;
    }
    if (base != 0 && base != 1) {
      throw ArgumentError('Invalid confirmed request page base');
    }
    _confirmedRequestBase = base;
    await _load(
      refresh: false,
      requestPage: state.data!.pageNumber! + 1 + base,
    );
  }

  Future<void> _load({required bool refresh, int? requestPage}) async {
    final revision = refresh ? ++_revision : _revision;
    final previous = refresh ? DiscoveryListData<T>() : state.data!;
    emit(
      BaseState(
        status: refresh ? BaseStatus.loading : BaseStatus.success,
        data: DiscoveryListData<T>(
          items: previous.items,
          pageNumber: previous.pageNumber,
          totalPages: previous.totalPages,
          totalDataCount: previous.totalDataCount,
          loadingMore: !refresh,
        ),
      ),
    );
    final result = await fetch(requestPage);
    if (isClosed || revision != _revision) return;
    result.fold(
      (failure) {
        emit(
          BaseState(
            status: refresh ? BaseStatus.failure : BaseStatus.success,
            error: failure,
            data: DiscoveryListData<T>(
              items: previous.items,
              pageNumber: previous.pageNumber,
              totalPages: previous.totalPages,
              totalDataCount: previous.totalDataCount,
              pageFailure: refresh ? null : failure,
            ),
          ),
        );
      },
      (page) {
        // Refuse a repeated/skipped page instead of silently skipping or looping.
        final wrongPage =
            !refresh && page.pageNumber != previous.pageNumber! + 1;
        final ids = <Object>{};
        final merged = <T>[];
        for (final item in [...previous.items, if (!wrongPage) ...page.data]) {
          final id = itemId(item);
          if (id != null && ids.add(id)) merged.add(item);
        }
        emit(
          BaseState.success(
            data: DiscoveryListData<T>(
              items: List.unmodifiable(merged),
              pageNumber: wrongPage ? previous.pageNumber : page.pageNumber,
              totalPages: wrongPage ? previous.totalPages : page.totalPages,
              totalDataCount: wrongPage
                  ? previous.totalDataCount
                  : page.totalDataCount,
              paginationBlocked:
                  wrongPage ||
                  (_confirmedRequestBase == null &&
                      page.pageNumber != null &&
                      page.totalPages != null &&
                      page.pageNumber! + 1 < page.totalPages!),
            ),
          ),
        );
      },
    );
  }
}

const promotionFilterTypes = [
  'buy_x_get_y',
  'buy_x_get_y_discount',
  'spend_x_get_y',
  'direct_discount',
];

@injectable
class OffersCubit extends DiscoveryListCubit<PromotionModel> {
  final PromotionsRepositoryImpl repository;
  String? type;
  OffersCubit(this.repository);
  Future<void> filter(String? value) {
    if (value != null && !promotionFilterTypes.contains(value)) {
      throw ArgumentError('Unsupported promotion filter');
    }
    if (type == value && !state.isInitial) return Future.value();
    type = value;
    return refresh();
  }

  @override
  Future<Either<Failure, PaginatedResponse<PromotionModel>>> fetch(int? page) =>
      repository.getPromotions(
        params: PromotionParams(page: page, perPage: 20, type: type),
      );
  @override
  Object? itemId(PromotionModel item) => item.id;
}

@injectable
class BundlesCubit extends DiscoveryListCubit<BundleModel> {
  final PromotionsRepositoryImpl repository;
  BundlesCubit(this.repository);
  @override
  Future<Either<Failure, PaginatedResponse<BundleModel>>> fetch(int? page) =>
      repository.getBundles(params: PaginationParams(page: page, perPage: 20));
  @override
  Object? itemId(BundleModel item) => item.id;
}

@injectable
class PromotionProductsCubit extends DiscoveryListCubit<ProductModel> {
  final PromotionsRepositoryImpl repository;
  num? _id;
  String? _role;
  PromotionProductsCubit(this.repository);
  Future<void> select(num id, String? role) {
    if (role != null && !['buy', 'get', 'discount'].contains(role)) {
      throw ArgumentError('Unsupported product role');
    }
    if (_id == id && _role == role && !state.isInitial) return Future.value();
    _id = id;
    _role = role;
    return refresh();
  }

  @override
  Future<Either<Failure, PaginatedResponse<ProductModel>>> fetch(int? page) =>
      repository.getPromotionProducts(
        id: _id!,
        params: PromotionProductsParams(page: page, perPage: 20, role: _role),
      );
  @override
  Object? itemId(ProductModel item) => item.id;
}
