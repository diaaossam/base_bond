import '../checkout/checkout_cubit.dart';
import '../../../../../core/enum/deleivery_method.dart';
import '../../../../../core/utils/api_config.dart';
import 'dart:async';
import 'dart:convert';
import 'package:bond/core/bloc/helper/base_state.dart';
import 'package:bond/core/bloc/helper/either_extensions.dart';
import 'package:bond/features/orders/data/models/request/cart_params.dart';
import 'package:bond/features/orders/data/models/response/coupon_model.dart';
import 'package:bond/features/orders/data/models/response/points_model.dart';
import 'package:bond/features/orders/data/repositories/order_repository_impl.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../data/models/response/orders.dart';
import '../../../data/models/request/bundle_cart_item.dart';
import '../../../../promotions/data/models/response/bundle_model.dart';
import '../../../../../generated/l10n.dart';
import '../../../../../core/utils/app_strings.dart';
import 'cart_state_data.dart';

@Injectable()
class CartCubit extends Cubit<BaseState<CartStateData>>
    with AsyncHandler<CartStateData> {
  final OrderRepositoryImpl orderRepository;
  final SharedPreferences sharedPreferences;

  TextEditingController discount = TextEditingController();

  CartCubit(this.orderRepository, this.sharedPreferences)
    : super(BaseState.initial(data: const CartStateData()));

  CheckoutCubit? _checkout;
  CheckoutCubit get checkout =>
      _checkout ??= CheckoutCubit(orderRepository, sharedPreferences);

  Future<bool> clearQuotedPurchase({
    required int revision,
    required (String?, bool?) session,
  }) async {
    if (isClosed ||
        revision != purchasingRevision ||
        session != (ApiConfig.userToken, ApiConfig.isGuest)) {
      return false;
    }
    await clearCartOptimistically();
    return !state.isFailure;
  }

  @override
  Future<void> close() async {
    await _checkout?.close();
    await super.close();
  }

  int _quotePreviewUsers = 0;
  bool get quotePreviewActive => _quotePreviewUsers > 0;

  VoidCallback beginQuotePreview() {
    _quotePreviewUsers++;
    var released = false;
    return () {
      if (!released) {
        released = true;
        _quotePreviewUsers--;
      }
    };
  }

  void setQuoteCouponCode(String code) {
    _couponRevision++;
    final normalized = code.trim();
    if (normalized.isEmpty) {
      deleteCoupon();
      return;
    }
    discount.text = normalized;
    sharedPreferences.setString(
      'coupon',
      jsonEncode(CouponModel(couponCode: normalized).toJson()),
    );
    emit(
      state.success(
        data: state.data!.copyWith(
          couponCode: normalized,
          couponModel: null,
          couponDiscount: 0,
        ),
        identifier: 'quote_coupon',
      ),
    );
  }

  int get purchasingRevision =>
      _cartRevision + _couponRevision + _bundleRevision;
  int _cartRevision = 0;
  int _cartClearGeneration = 0;
  Future<void>? _productChanges;

  Future<void> _queueProductChange(Future<void> Function() change) {
    final operation = (_productChanges ?? Future<void>.value()).then(
      (_) => change(),
    );
    _productChanges = operation.then<void>(
      (_) {},
      onError: (Object error, StackTrace stack) {},
    );
    return operation;
  }

  int _couponRevision = 0;
  int _bundleRevision = 0;
  int _bundleClearGeneration = 0;
  bool _bundlesLoaded = false;
  bool get bundleSelectionsLoaded =>
      _bundlesLoaded && _bundleSession == _currentBundleSession;
  (String?, bool?)? _bundleSession;
  (String?, bool?) get _currentBundleSession => (
    sharedPreferences.getString(AppStrings.userToken),
    sharedPreferences.getBool(AppStrings.isGuest),
  );
  Future<bool>? _bundleRestore;

  /* ======================== Cart ======================== */

  Future<void> getCartData() async {
    final revision = _cartRevision;
    await _productChanges;
    if (isClosed) return;
    await handleAsync<List<CartItem>>(
      identifier: 'cart',
      call: () => orderRepository.getCartList(),
      onSuccess: (list) {
        if (revision != _cartRevision) return state.data!;
        final totals = _calculateTotals(list);
        return state.data!.copyWith(
          cartList: list,
          amount: totals.amount,
          totalCount: totals.totalCount,
        );
      },
    );

    await restoreBundles();
    if (!isClosed) initCoupon();
  }

  Future<void> addToCart(CartItem cartModel) {
    _cartRevision++;
    final generation = _cartClearGeneration;
    return _queueProductChange(() async {
      if (!isClosed && generation == _cartClearGeneration) {
        await _addToCart(cartModel);
      }
    });
  }

  Future<void> _addToCart(CartItem cartModel) async {
    _couponRevision++;
    if (!quotePreviewActive) sharedPreferences.remove("coupon");
    final list = List<CartItem>.from(state.data!.cartList);

    final index = list.indexWhere((e) => e.productId == cartModel.productId);

    if (index != -1) {
      list[index] = list[index].copyWith(qty: (list[index].qty ?? 1) + 1);
    } else {
      list.add(cartModel);
    }

    final totals = _calculateTotals(list);

    emit(
      state.success(
        data: state.data!.copyWith(
          cartList: list,
          amount: totals.amount,
          totalCount: totals.totalCount,
          couponCode: quotePreviewActive ? state.data!.couponCode : null,
          couponModel: null,
          couponDiscount: 0,
        ),
      ),
    );

    await handleAsync(
      call: () => orderRepository.addProductToCart(cartProductList: list),
      onSuccess: (_) => state.data!,
    );
  }

  Future<void> deleteItemFromCart({required String id}) {
    _cartRevision++;
    final generation = _cartClearGeneration;
    return _queueProductChange(() async {
      if (!isClosed && generation == _cartClearGeneration) {
        await _deleteItemFromCart(id: id);
      }
    });
  }

  Future<void> _deleteItemFromCart({required String id}) async {
    _couponRevision++;
    if (!quotePreviewActive) sharedPreferences.remove("coupon");
    final list = List<CartItem>.from(state.data!.cartList)
      ..removeWhere((e) => e.productId.toString() == id);

    final totals = _calculateTotals(list);

    emit(
      state.success(
        data: state.data!.copyWith(
          cartList: list,
          amount: totals.amount,
          totalCount: totals.totalCount,
          couponCode: quotePreviewActive ? state.data!.couponCode : null,
          couponModel: null,
          couponDiscount: 0,
        ),
      ),
    );

    await handleAsync(
      call: () =>
          orderRepository.deleteProductFromCart(cartProductList: list, id: id),
      onSuccess: (_) => state.data!,
    );
  }

  Future<void> setQuantity({
    required String productId,
    required bool isIncrease,
  }) {
    _cartRevision++;
    final generation = _cartClearGeneration;
    return _queueProductChange(() async {
      if (!isClosed && generation == _cartClearGeneration) {
        await _setQuantity(productId: productId, isIncrease: isIncrease);
      }
    });
  }

  Future<void> _setQuantity({
    required String productId,
    required bool isIncrease,
  }) async {
    final generation = _cartClearGeneration;
    _couponRevision++;
    if (!quotePreviewActive) sharedPreferences.remove("coupon");
    await handleAsync<List<CartItem>>(
      call: () => orderRepository.setQuantity(
        productId: productId,
        cartProductList: List<CartItem>.from(state.data!.cartList),
        isIncrease: isIncrease,
      ),
      onSuccess: (list) {
        if (generation != _cartClearGeneration) return state.data!;
        final totals = _calculateTotals(list);
        return state.data!.copyWith(
          cartList: list,
          amount: totals.amount,
          totalCount: totals.totalCount,
          couponCode: quotePreviewActive ? state.data!.couponCode : null,
          couponModel: null,
          couponDiscount: 0,
        );
      },
    );
  }

  /* ======================== Bundles ======================== */

  Future<bool> restoreBundles() {
    if (_bundleRestore != null) return _bundleRestore!;
    final revision = _bundleRevision;
    return _bundleRestore = _loadBundles(revision);
  }

  Future<bool> _loadBundles(int revision) async {
    final session = _currentBundleSession;
    try {
      final result = await orderRepository.getBundleCartList();
      if (isClosed || session != _currentBundleSession) return false;
      return result.fold(
        (failure) {
          if (revision == _bundleRevision) {
            emit(
              BaseState.failure(
                data: state.data,
                error: failure.message,
                identifier: 'bundle_cart',
              ),
            );
          }
          return false;
        },
        (bundles) {
          if (revision == _bundleRevision) {
            _bundlesLoaded = true;
            _bundleSession = session;
            emit(
              state.success(
                data: state.data!.copyWith(
                  bundleCartList: List.unmodifiable(bundles),
                ),
                identifier: 'bundles',
              ),
            );
          }
          return true;
        },
      );
    } finally {
      _bundleRestore = null;
    }
  }

  Future<bool> _ensureBundlesLoaded() async =>
      (_bundlesLoaded && _bundleSession == _currentBundleSession) ||
      await restoreBundles();

  Future<bool> _saveBundles(List<BundleCartItem> bundles) async {
    final revision = ++_bundleRevision;
    final snapshot = List<BundleCartItem>.unmodifiable(bundles);
    emit(
      state.success(
        data: state.data!.copyWith(bundleCartList: snapshot),
        identifier: 'bundles',
      ),
    );
    final result = await orderRepository.saveBundleCartList(bundles: snapshot);
    return result.fold((failure) {
      if (!isClosed && revision == _bundleRevision) {
        emit(
          BaseState.failure(
            data: state.data,
            error: failure.message,
            identifier: 'bundle_cart',
          ),
        );
      }
      return false;
    }, (_) => true);
  }

  Future<bool> addBundle(BundleModel bundle) async {
    final generation = _bundleClearGeneration;
    if (!await _ensureBundlesLoaded() ||
        isClosed ||
        generation != _bundleClearGeneration) {
      return false;
    }
    final id = bundle.id;
    if (id == null || !id.isFinite || id < 1 || id != id.toInt()) return false;
    final list = List<BundleCartItem>.from(bundleCartList);
    final index = list.indexWhere((item) => item.promotionId == id);
    final selection = BundleCartItem(
      promotionId: id.toInt(),
      quantity: index < 0 ? 1 : list[index].quantity + 1,
      snapshot: bundle,
    );
    if (!selection.allowsQuantity(selection.quantity)) return false;
    if (index < 0) {
      list.add(selection);
    } else {
      list[index] = selection;
    }
    return _saveBundles(list);
  }

  Future<bool> setBundleQuantity({
    required int promotionId,
    required bool isIncrease,
  }) async {
    final generation = _bundleClearGeneration;
    if (!await _ensureBundlesLoaded() ||
        isClosed ||
        generation != _bundleClearGeneration) {
      return false;
    }
    final list = List<BundleCartItem>.from(bundleCartList);
    final index = list.indexWhere((item) => item.promotionId == promotionId);
    if (index < 0) return false;
    final item = list[index];
    final quantity = item.quantity + (isIncrease ? 1 : -1);
    if (quantity == 0) {
      list.removeAt(index);
    } else {
      if (isIncrease && !item.allowsQuantity(quantity)) return false;
      list[index] = item.copyWith(quantity: quantity);
    }
    return _saveBundles(list);
  }

  Future<bool> removeBundle({required int promotionId}) async {
    final generation = _bundleClearGeneration;
    if (!await _ensureBundlesLoaded() ||
        isClosed ||
        generation != _bundleClearGeneration) {
      return false;
    }
    return _saveBundles(
      bundleCartList.where((item) => item.promotionId != promotionId).toList(),
    );
  }

  Future<void> clearBundles() async {
    _bundleClearGeneration++;
    final revision = ++_bundleRevision;
    _bundlesLoaded = true;
    _bundleSession = _currentBundleSession;
    emit(
      state.success(
        data: state.data!.copyWith(bundleCartList: const []),
        identifier: 'bundles',
      ),
    );
    final result = await orderRepository.clearBundleCart();
    result.fold((failure) {
      if (!isClosed && revision == _bundleRevision) {
        emit(
          BaseState.failure(
            data: state.data,
            error: failure.message,
            identifier: 'bundle_cart',
          ),
        );
      }
    }, (_) {});
  }

  /* ======================== Coupon ======================== */

  void initCoupon() {
    final jsonString = sharedPreferences.getString("coupon");
    if (jsonString == null) return;

    final model = CouponModel.fromJson(json.decode(jsonString));

    double discountValue = !quotePreviewActive && model.amount != null
        ? model.amount!.toDouble()
        : 0;

    discount.text = model.couponCode ?? "";

    emit(
      state.success(
        data: state.data!.copyWith(
          couponModel: quotePreviewActive ? null : model,
          couponCode: model.couponCode,
          couponDiscount: discountValue,
        ),
      ),
    );
  }

  Future<void> applyCoupon({required String code, required num amount}) async {
    final revision = ++_couponRevision;
    await handleAsync<CouponModel>(
      identifier: 'coupon',
      call: () => orderRepository.applyPromoCode(code: code, amount: amount),
      onSuccess: (coupon) {
        if (revision != _couponRevision) return state.data!;
        double discountValue = 0;
        if (coupon.isValid == true) {
          discountValue = coupon.amount!.toDouble();
          sharedPreferences.setString(
            "coupon",
            json.encode(coupon.copyWith(couponCode: code).toJson()),
          );
        }
        return state.data!.copyWith(
          couponModel: coupon,
          couponCode: code,
          couponDiscount: discountValue,
        );
      },
    );
  }

  void deleteCoupon() {
    _couponRevision++;
    sharedPreferences.remove("coupon");
    discount.clear();

    emit(
      state.success(
        data: state.data!.copyWith(
          couponModel: null,
          couponCode: null,
          couponDiscount: 0,
        ),
      ),
    );
  }

  /* ======================== Points ======================== */

  Future<void> getOrderPoints({required num price}) async {
    await handleAsync<PointsModel>(
      identifier: 'points',
      call: () => orderRepository.getOrderPoints(orderPoints: price),
      onSuccess: (points) {
        return state.data!.copyWith(pointsModel: points);
      },
    );
  }

  void applyPoints({
    required AvailablePoints applies,
    required num deleiveryAmount,
  }) {
    emit(
      state.success(
        data: state.data!.copyWith(
          availablePoints: applies,
          pointDiscount: applies.discount?.toDouble() ?? 0,
        ),
      ),
    );
  }

  /* ======================== Order ======================== */

  Future<void> placeOrder({required CartParams cart}) async {
    if (quotePreviewActive ||
        sharedPreferences.containsKey(CheckoutCubit.pendingKey) ||
        _checkout?.state.data?.blocksSubmission == true) {
      emit(
        BaseState.failure(
          data: state.data,
          error: S.current.quotePreviewCheckoutBlocked,
          identifier: 'quote_preview_checkout',
        ),
      );
      return;
    }
    // Until Quote integration, the existing order payload cannot include bundles.
    if (!await _ensureBundlesLoaded() || isClosed) return;
    if (quotePreviewActive ||
        hasBundles ||
        sharedPreferences.containsKey(CheckoutCubit.pendingKey) ||
        _checkout?.state.data?.blocksSubmission == true) {
      emit(
        BaseState.failure(
          data: state.data,
          error: quotePreviewActive
              ? S.current.quotePreviewCheckoutBlocked
              : S.current.bundleCheckoutPending,
          identifier: 'bundle_checkout',
        ),
      );
      return;
    }
    if (cart.deliveryMethod == DeliveryMethod.pharmacy_pickup &&
        (cart.pharmacyBranchId == null || cart.pharmacyBranchId! <= 0)) {
      emit(
        BaseState.failure(
          data: state.data,
          error: S.current.choosePharmacyBranch,
          identifier: 'pickup_branch',
        ),
      );
      return;
    }
    await handleAsync<Orders>(
      identifier: 'placeOrder',
      call: () => orderRepository.placeOrder(placeOrderModel: cart),
      onSuccess: (order) {
        sharedPreferences.remove("coupon");
        return state.data!.copyWith(orders: order);
      },
    );
  }

  Future<void> clearCartOptimistically() async {
    _cartRevision++;
    _cartClearGeneration++;
    final revision = ++_bundleRevision;
    _bundleClearGeneration++;
    _bundlesLoaded = true;
    _bundleSession = _currentBundleSession;
    _couponRevision++;
    emit(state.success(data: const CartStateData()));
    final clearBundles = orderRepository.clearBundleCart();
    final clearProducts = _queueProductChange(() async {
      await sharedPreferences.remove("cartList");
    });
    await Future.wait([clearProducts, sharedPreferences.remove("coupon")]);
    final result = await clearBundles;
    result.fold((failure) {
      if (!isClosed && revision == _bundleRevision) {
        emit(
          BaseState.failure(
            data: state.data,
            error: failure.message,
            identifier: 'bundle_cart',
          ),
        );
      }
    }, (_) {});
  }

  void refreshOnAddressChange() {
    getCartData();
  }

  /* ======================== Getters ======================== */

  List<CartItem> get cartList => state.data?.cartList ?? [];

  List<BundleCartItem> get bundleCartList =>
      state.data?.bundleCartList ?? const [];

  bool get hasBundles => state.data?.hasBundles ?? false;

  bool get isEmpty => state.data?.isEmpty ?? true;

  double get amount => state.data?.amount ?? 0.0;

  String? get couponCode => state.data?.couponCode;

  double get couponDiscount => state.data?.couponDiscount ?? 0.0;

  double get pointDiscount => state.data?.pointDiscount ?? 0.0;

  bool get isFreeDeleivery => state.data?.isFreeDelivery ?? false;

  AvailablePoints? get availablePoints => state.data?.availablePoints;

  static const double freeDeliveryThreshold = 50000.0;

  /* ======================== Helpers ======================== */

  ({double amount, num totalCount}) _calculateTotals(List<CartItem> list) {
    double amount = 0;
    num totalCount = 0;

    for (final item in list) {
      amount += (item.currentItemPrice ?? 0) * (item.qty ?? 1);
      totalCount += item.qty ?? 1;
    }

    return (amount: amount, totalCount: totalCount);
  }
}
