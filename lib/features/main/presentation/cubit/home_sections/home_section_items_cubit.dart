import 'package:bloc/bloc.dart';
import 'package:bond/core/bloc/helper/base_state.dart';
import 'package:bond/core/services/network/error/failures.dart';
import 'package:bond/features/main/data/models/home_section_model.dart';
import 'package:bond/features/main/data/repositories/main_repository_impl.dart';
import 'package:bond/features/product/data/models/response/brand_model.dart';
import 'package:bond/features/product/data/models/response/product_model.dart';
import 'package:bond/features/promotions/data/models/response/bundle_model.dart';
import 'package:equatable/equatable.dart';

class HomeSectionItemsData extends Equatable {
  const HomeSectionItemsData({
    this.section = const HomeSectionModel(),
    this.pageNumber,
    this.totalPages,
    this.totalDataCount,
    this.loadingMore = false,
    this.pageFailure,
    this.unavailable = false,
  });

  final HomeSectionModel section;
  final int? pageNumber;
  final int? totalPages;
  final int? totalDataCount;
  final bool loadingMore;
  final Failure? pageFailure;
  final bool unavailable;

  bool get hasMore =>
      !unavailable &&
      nextHomeSectionRequestPage(
            pageNumber: pageNumber,
            totalPages: totalPages,
          ) !=
          null;

  @override
  List<Object?> get props => [
    section.id,
    section.title,
    section.itemType,
    section.products.length,
    section.bundles.length,
    section.brands.length,
    pageNumber,
    totalPages,
    totalDataCount,
    loadingMore,
    pageFailure,
    unavailable,
  ];
}

class HomeSectionItemsCubit extends Cubit<BaseState<HomeSectionItemsData>> {
  HomeSectionItemsCubit(this._repository)
    : super(BaseState.initial(data: const HomeSectionItemsData()));

  final MainRepositoryImpl _repository;
  num? _sectionId;
  String? _itemType;
  int _revision = 0;

  bool get _busy => state.isLoading || (state.data?.loadingMore ?? false);

  Future<void> open({required num sectionId, required String itemType}) {
    _sectionId = sectionId;
    _itemType = itemType;
    return refresh();
  }

  Future<void>? _refreshing;

  Future<void> refresh() {
    final current = _refreshing;
    if (current != null) return current;
    final run = _load(refresh: true);
    _refreshing = run;
    return run.whenComplete(() {
      if (identical(_refreshing, run)) _refreshing = null;
    });
  }

  Future<void> loadMore() async {
    final data = state.data;
    if (_busy || data == null || _sectionId == null) return;
    final requestPage = nextHomeSectionRequestPage(
      pageNumber: data.pageNumber,
      totalPages: data.totalPages,
    );
    if (requestPage == null) return;
    await _load(refresh: false, requestPage: requestPage);
  }

  Future<void> _load({
    required bool refresh,
    int requestPage = homeSectionFirstRequestPage,
  }) async {
    final sectionId = _sectionId;
    if (sectionId == null) return;
    final revision = refresh ? ++_revision : _revision;
    final previous = state.data ?? const HomeSectionItemsData();
    emit(
      BaseState(
        status: refresh ? BaseStatus.loading : BaseStatus.success,
        data: HomeSectionItemsData(
          section: refresh ? const HomeSectionModel() : previous.section,
          pageNumber: refresh ? null : previous.pageNumber,
          totalPages: refresh ? null : previous.totalPages,
          totalDataCount: refresh ? null : previous.totalDataCount,
          loadingMore: !refresh,
        ),
      ),
    );
    final response = await _repository.getHomeSectionItems(
      id: sectionId,
      page: requestPage,
      itemType: _itemType,
    );
    if (isClosed || revision != _revision) return;
    response.fold(
      (failure) {
        if (failure.statusCode == 404) {
          emit(
            BaseState.failure(
              error: failure,
              data: const HomeSectionItemsData(unavailable: true),
            ),
          );
          return;
        }
        emit(
          BaseState.failure(
            error: failure,
            data: HomeSectionItemsData(
              section: refresh ? const HomeSectionModel() : previous.section,
              pageNumber: refresh ? null : previous.pageNumber,
              totalPages: refresh ? null : previous.totalPages,
              totalDataCount: refresh ? null : previous.totalDataCount,
              pageFailure: refresh ? null : failure,
            ),
          ),
        );
      },
      (page) {
        final expectedPage = requestPage - 1;
        final aligned =
            page.pageNumber == null || page.pageNumber == expectedPage;
        if (!aligned && !refresh) {
          emit(
            BaseState.success(
              data: HomeSectionItemsData(
                section: previous.section,
                pageNumber: previous.pageNumber,
                totalPages: previous.pageNumber == null
                    ? 0
                    : previous.pageNumber! + 1,
                totalDataCount: previous.totalDataCount,
              ),
            ),
          );
          return;
        }
        emit(
          BaseState.success(
            data: HomeSectionItemsData(
              section: refresh
                  ? page.section
                  : _append(previous.section, page.section),
              pageNumber: page.pageNumber,
              totalPages: page.pageNumber == null ? null : page.totalPages,
              totalDataCount: page.totalDataCount,
            ),
          ),
        );
      },
    );
  }

  HomeSectionModel _append(HomeSectionModel previous, HomeSectionModel next) {
    if (previous.itemType != null &&
        next.itemType != null &&
        previous.itemType != next.itemType) {
      return next;
    }
    return HomeSectionModel(
      id: next.id ?? previous.id,
      title: next.title ?? previous.title,
      source: next.source ?? previous.source,
      itemType: next.itemType ?? previous.itemType,
      products: _dedupe<ProductModel>([
        ...previous.products,
        ...next.products,
      ], (item) => item.id),
      bundles: _dedupe<BundleModel>([
        ...previous.bundles,
        ...next.bundles,
      ], (item) => item.id),
      brands: _dedupe<BrandModel>([
        ...previous.brands,
        ...next.brands,
      ], (item) => item.id),
    );
  }
}

List<T> _dedupe<T>(List<T> items, Object? Function(T item) idOf) {
  final ids = <Object>{};
  final merged = <T>[];
  for (final item in items) {
    final id = idOf(item);
    if (id != null && !ids.add(id)) continue;
    merged.add(item);
  }
  return merged;
}
