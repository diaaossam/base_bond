import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/bloc/helper/base_state.dart';
import '../../../data/models/request/compare_products_params.dart';
import '../../../data/models/response/product_comparison_model.dart';
import '../../../data/repositories/product_repository_impl.dart';

class ProductComparisonCubit extends Cubit<BaseState<ProductComparison>> {
  ProductComparisonCubit(this._repository) : super(const BaseState());

  final ProductRepositoryImpl _repository;
  int _revision = 0;
  bool _busy = false;
  List<num>? _pendingIds;
  List<num>? _loadedIds;

  Future<void> load(List<num> rawIds, {bool force = false}) async {
    final ids = CompareProductsParams.normalize(rawIds);
    if (_busy && _sameIds(_pendingIds, ids)) return;
    if (!force && state.isSuccess && _sameIds(_loadedIds, ids)) return;

    final revision = ++_revision;
    _pendingIds = ids;
    _busy = true;
    emit(BaseState.loading());
    try {
      if (ids.length < CompareProductsParams.minimum) {
        if (revision != _revision) return;
        _loadedIds = ids;
        emit(BaseState.success(data: const ProductComparison()));
        return;
      }
      final result = await _repository.compareProducts(ids);
      if (revision != _revision) return;
      result.fold(
        (failure) {
          _loadedIds = null;
          emit(BaseState.failure(error: failure.message));
        },
        (comparison) {
          _loadedIds = ids;
          emit(BaseState.success(data: comparison));
        },
      );
    } finally {
      if (revision == _revision) _busy = false;
    }
  }

  bool _sameIds(List<num>? left, List<num> right) {
    if (left == null || left.length != right.length) return false;
    for (var index = 0; index < left.length; index++) {
      if (left[index] != right[index]) return false;
    }
    return true;
  }
}
