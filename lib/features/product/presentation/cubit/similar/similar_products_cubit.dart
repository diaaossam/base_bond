import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/bloc/helper/base_state.dart';
import '../../../data/models/response/product_model.dart';
import '../../../data/repositories/product_repository_impl.dart';

class SimilarProductsCubit extends Cubit<BaseState<List<ProductModel>>> {
  SimilarProductsCubit(this._repository) : super(const BaseState());

  final ProductRepositoryImpl _repository;
  num? _productId;
  int _generation = 0;
  Future<void>? _pending;

  Future<void> load(num productId, {bool force = false}) {
    if (productId <= 0) {
      _generation++;
      _productId = productId;
      _pending = null;
      emit(BaseState.success(data: const <ProductModel>[]));
      return Future.value();
    }
    if (!force && _pending != null && _productId == productId) {
      return _pending!;
    }
    if (!force &&
        state.isSuccess &&
        _productId == productId &&
        state.data != null) {
      return Future.value();
    }
    _productId = productId;
    final generation = ++_generation;
    emit(BaseState.loading());
    return _pending = _fetch(productId, generation);
  }

  Future<void> _fetch(num productId, int generation) async {
    try {
      final result = await _repository.getSimilarProducts(productId);
      if (isClosed || generation != _generation) return;
      result.fold(
        (failure) => emit(BaseState.failure(error: failure.message)),
        (products) => emit(BaseState.success(data: products)),
      );
    } finally {
      if (generation == _generation) _pending = null;
    }
  }
}

SimilarProductsCubit? lookupSimilarProducts(BuildContext context) {
  try {
    return BlocProvider.of<SimilarProductsCubit>(context);
  } on FlutterError {
    return null;
  }
}
