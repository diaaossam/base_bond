part of 'product_cubit.dart';

class ProductState {
  ProductState({ProductParams? params, PagingState<int, ProductModel>? paging})
    : params = params ?? ProductParams(),
      paging = paging ?? PagingState();

  final ProductParams params;
  final PagingState<int, ProductModel> paging;
}
