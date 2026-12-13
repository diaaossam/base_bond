import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/request/compare_products_params.dart';
import '../../../data/models/response/product_model.dart';

enum CompareToggleResult { added, removed, limit, ignored }

class CompareSelectionState extends Equatable {
  const CompareSelectionState({this.products = const []});

  final List<ProductModel> products;

  List<num> get ids => [
    for (final product in products)
      if (product.id != null) product.id!,
  ];

  bool get canCompare => products.length >= CompareProductsParams.minimum;

  bool contains(num? id) =>
      id != null && products.any((product) => product.id == id);

  @override
  List<Object?> get props => [ids];
}

CompareSelectionCubit? lookupCompareSelection(BuildContext context) {
  try {
    return BlocProvider.of<CompareSelectionCubit>(context);
  } on FlutterError {
    return null;
  }
}

class CompareSelectionCubit extends Cubit<CompareSelectionState> {
  CompareSelectionCubit() : super(const CompareSelectionState());

  static const int maxProducts = CompareProductsParams.maximum;

  CompareToggleResult toggle(ProductModel product) {
    final id = product.id;
    if (id == null || id <= 0) return CompareToggleResult.ignored;
    final index = state.products.indexWhere((item) => item.id == id);
    if (index >= 0) {
      final next = [...state.products]..removeAt(index);
      emit(CompareSelectionState(products: next));
      return CompareToggleResult.removed;
    }
    if (state.products.length >= maxProducts) {
      return CompareToggleResult.limit;
    }
    emit(CompareSelectionState(products: [...state.products, product]));
    return CompareToggleResult.added;
  }

  void remove(num? id) {
    if (id == null || !state.contains(id)) return;
    emit(
      CompareSelectionState(
        products: [
          for (final product in state.products)
            if (product.id != id) product,
        ],
      ),
    );
  }

  void clear() {
    if (state.products.isEmpty) return;
    emit(const CompareSelectionState());
  }
}
