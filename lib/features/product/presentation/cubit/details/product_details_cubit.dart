import 'package:bloc/bloc.dart';
import 'package:bond/core/bloc/helper/base_state.dart';
import 'package:bond/features/product/data/repositories/product_repository_impl.dart';
import 'package:injectable/injectable.dart';

import '../../../../../core/bloc/helper/either_extensions.dart';
import '../../../../orders/data/models/request/cart_params.dart';
import '../../../data/models/response/product_model.dart';

@Injectable()
class ProductDetailsCubit extends Cubit<BaseState<CartItem>>
    with AsyncHandler<CartItem> {
  final ProductRepositoryImpl productRepositoryImpl;

  ProductDetailsCubit(this.productRepositoryImpl) : super(BaseState());

  ProductModel? _catalogProduct;
  ProductModel? get catalogProduct => _catalogProduct;
  Future<void>? _pendingDetails;
  num? _requestedId;
  num? _loadedId;
  int _detailsGeneration = 0;

  Future<void> getProductDetails({
    required num id,
    ProductModel? productModel,
    bool forceRefresh = false,
  }) {
    if (_requestedId == id && _pendingDetails != null) return _pendingDetails!;
    if (!forceRefresh &&
        _loadedId == id &&
        _requestedId == id &&
        _catalogProduct?.id == id) {
      return Future.value();
    }
    if (_catalogProduct?.id != id) {
      _catalogProduct = null;
      emit(BaseState.initial());
      if (productModel != null) initCartData(productModel: productModel);
    }
    _requestedId = id;
    final generation = ++_detailsGeneration;
    emit(BaseState.loading(data: state.data, identifier: 'product_details'));
    return _pendingDetails = _refreshDetails(id, generation);
  }

  Future<void> _refreshDetails(num id, int generation) async {
    try {
      final result = await productRepositoryImpl.getProductDetails(id);
      if (isClosed || generation != _detailsGeneration) return;
      result.fold(
        (failure) => emit(
          BaseState.failure(
            data: state.data,
            error: failure.message,
            identifier: 'product_details',
          ),
        ),
        (product) {
          _catalogProduct = product;
          _loadedId = id;
          if (state.data == null) {
            initCartData(productModel: product);
          }
          // Refresh only the display snapshot; retain the draft's purchasing fields.
          emit(
            BaseState.success(
              data: state.data!.copyWith(productModel: product),
              identifier: 'product_details',
            ),
          );
        },
      );
    } finally {
      if (generation == _detailsGeneration) _pendingDetails = null;
    }
  }

  Future<void> toggleWishlist({required num id}) async {
    emit(state.loading(identifier: 'toggle_wishlist'));
    emit(state.success(data: state.data, identifier: 'toggle_wishlist'));
  }

  void updateCartItem({required CartItem item}) {
    emit(state.success(data: item, identifier: 'update_cart_item'));
  }

  void initCartData({required ProductModel productModel}) {
    _catalogProduct ??= productModel;
    final stock = productModel.currentStock != null
        ? (num.tryParse(productModel.currentStock!) ?? 0)
        : null;
    final price = productModel.salePrice ?? 0;

    CartItem cartItem = (state.data ?? CartItem()).copyWith(
      currentItemPrice: price,
      productModel: productModel,
      price: price,
      stock: stock,
      qty: 1,
      productId: productModel.id,
    );
    emit(state.success(data: cartItem, identifier: 'init_cart_data'));
  }

  Future<void> notifyWhenAvailable({required num productId}) async {
    await handleAsync(
      identifier: 'notify_when_available',
      call: () => productRepositoryImpl.notifyWhenAvailable(productId),
      onSuccess: (data) => state.data ?? CartItem(),
    );
  }
}
