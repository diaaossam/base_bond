import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:bond/features/product/data/models/request/product_params.dart';
import 'package:bond/features/product/data/models/response/product_model.dart';
import 'package:bond/features/product/data/repositories/product_repository_impl.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:injectable/injectable.dart';

part 'product_state.dart';

@Injectable()
class ProductCubit extends Cubit<ProductState> {
  ProductCubit(this.productRepository) : super(ProductState());

  final ProductRepositoryImpl productRepository;
  Timer? _debounce;
  int _generation = 0;
  int _nextPage = 1;

  void initialize(ProductParams params) {
    _debounce?.cancel();
    _debounce = null;
    _reset(params.copyWith(page: 1));
  }

  void search(String value) {
    final query = state.params.copyWith(search: value);
    if (query == state.params) return;

    _debounce?.cancel();
    _reset(query);
    _debounce = Timer(const Duration(milliseconds: 600), () {
      _debounce = null;
      loadNextPage();
    });
  }

  void applyFilters(ProductParams filters) {
    final query = filters.copyWith(search: state.params.search, page: 1);
    if (query == state.params) return;

    _debounce?.cancel();
    _debounce = null;
    _reset(query);
    loadNextPage();
  }

  void _reset(ProductParams params) {
    _generation++;
    _nextPage = 1;
    emit(ProductState(params: params));
  }

  Future<void> loadNextPage() async {
    final paging = state.paging;
    if (isClosed ||
        _debounce != null ||
        paging.isLoading ||
        !paging.hasNextPage) {
      return;
    }

    final generation = _generation;
    final page = _nextPage;
    emit(
      ProductState(
        params: state.params,
        paging: paging.copyWith(isLoading: true, error: null),
      ),
    );

    final result = await productRepository.getProductPage(
      state.params.copyWith(page: page),
    );
    if (isClosed || generation != _generation) return;

    final updated = result.fold(
      (failure) => paging.copyWith(isLoading: false, error: failure),
      (response) {
        final seen = <num>{
          for (final product in paging.items ?? const <ProductModel>[])
            if (product.id != null) product.id!,
        };
        final products = response.data
            .where((product) => product.id == null || seen.add(product.id!))
            .toList();
        final currentPage = response.pageNumber ?? page;
        _nextPage = page + 1;
        return paging.copyWith(
          pages: [...?paging.pages, products],
          keys: [...?paging.keys, page],
          isLoading: false,
          error: null,
          hasNextPage: response.totalPages != null
              ? page < response.totalPages! &&
                    currentPage < response.totalPages!
              : response.data.isNotEmpty,
        );
      },
    );
    emit(ProductState(params: state.params, paging: updated));
    if (updated.items?.isEmpty == true &&
        updated.error == null &&
        updated.hasNextPage) {
      await loadNextPage();
    }
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}
