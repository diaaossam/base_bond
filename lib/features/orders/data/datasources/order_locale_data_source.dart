import 'dart:convert';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/request/cart_params.dart';
import '../models/request/bundle_cart_item.dart';
import '../../../../core/utils/app_strings.dart';

abstract class OrderLocaleDataSource {
  Future<List<BundleCartItem>> getBundleCartList();
  Future<bool> saveBundleCartList({required List<BundleCartItem> bundles});
  Future<bool> clearBundleCart();

  Future<bool> addProductToCart({required List<CartItem> cartProductList});

  Future<bool> deleteProductToCart({
    required List<CartItem> cartProductList,
    required String id,
  });

  Future<List<CartItem>> getCartList();

  List<CartItem> setQuantity({
    required List<CartItem> cartProductList,
    required String productId,
    required bool isIncrease,
  });

  Future<Unit> clearCartUseCase();
}

@Injectable(as: OrderLocaleDataSource)
class OrderLocaleDataSourceImpl implements OrderLocaleDataSource {
  final SharedPreferences sharedPreferences;
  final String _cart = "cartList";
  static const String bundleCartKey = "bundleCartList";
  Future<void> _bundleWrites = Future.value();

  OrderLocaleDataSourceImpl({required this.sharedPreferences});

  Future<bool> _queueBundleWrite(Future<bool> Function() write) {
    final session = (
      sharedPreferences.getString(AppStrings.userToken),
      sharedPreferences.getBool(AppStrings.isGuest),
    );
    final operation = _bundleWrites.then((_) {
      final currentSession = (
        sharedPreferences.getString(AppStrings.userToken),
        sharedPreferences.getBool(AppStrings.isGuest),
      );
      // Logout clears preferences. Never replay a queued selection into a new session.
      return session == currentSession ? write() : Future.value(true);
    });
    _bundleWrites = operation.then<void>(
      (_) {},
      onError: (Object error, StackTrace stack) {},
    );
    return operation;
  }

  @override
  Future<bool> saveBundleCartList({required List<BundleCartItem> bundles}) {
    final encoded = bundles.map((item) => jsonEncode(item.toJson())).toList();
    return _queueBundleWrite(() async {
      final saved = await sharedPreferences.setStringList(
        bundleCartKey,
        encoded,
      );
      if (!saved) throw StateError('Could not save bundle selections');
      return saved;
    });
  }

  @override
  Future<bool> clearBundleCart() => _queueBundleWrite(() async {
    final cleared = await sharedPreferences.remove(bundleCartKey);
    if (!cleared) throw StateError('Could not clear bundle selections');
    return cleared;
  });

  @override
  Future<List<BundleCartItem>> getBundleCartList() async {
    await _bundleWrites;
    final cached = sharedPreferences.get(bundleCartKey);
    if (cached is! List) return [];
    final selections = <int, BundleCartItem>{};
    for (final entry in cached) {
      if (entry is! String) continue;
      try {
        final item = BundleCartItem.fromJson(
          jsonDecode(entry) as Map<String, dynamic>,
        );
        selections[item.promotionId] = item;
      } on FormatException {
        continue;
      } on TypeError {
        continue;
      } on ArgumentError {
        continue;
      }
    }
    return selections.values.toList();
  }

  @override
  Future<Unit> clearCartUseCase() async {
    await clearBundleCart();
    if (sharedPreferences.containsKey(_cart)) {
      await sharedPreferences.remove(_cart);
    }
    return unit;
  }

  @override
  Future<bool> addProductToCart({
    required List<CartItem> cartProductList,
  }) async {
    List<String> carts = [];
    for (var cartModel in cartProductList) {
      final json = jsonEncode(cartModel.toJson());
      carts.add(json);
    }
    await sharedPreferences.setStringList(_cart, carts);
    return true;
  }

  @override
  Future<List<CartItem>> getCartList() async {
    List<String>? carts = [];
    if (sharedPreferences.containsKey(_cart)) {
      carts = sharedPreferences.getStringList(_cart);
    }
    List<CartItem> cartList = [];
    List<int> productIds = [];
    for (var cart in carts!) {
      final data = CartItem.fromJson(jsonDecode(cart));
      cartList.add(data);
      productIds.add(data.productId!.toInt());
    }
    return cartList;
  }

  @override
  Future<bool> deleteProductToCart({
    required List<CartItem> cartProductList,
    required String id,
  }) async {
    cartProductList.removeWhere(
      (cartItem) => cartItem.productId.toString() == id,
    );
    List<String> carts = [];
    for (var cartModel in cartProductList) {
      carts.add(jsonEncode(cartModel));
    }
    await sharedPreferences.setStringList(_cart, carts);
    return true;
  }

  @override
  List<CartItem> setQuantity({
    required List<CartItem> cartProductList,
    required String productId,
    required bool isIncrease,
  }) {
    final cartItemIndex = cartProductList.indexWhere(
      (cartItem) => cartItem.productId.toString() == productId,
    );
    if (cartItemIndex != -1) {
      CartItem? cartItem = cartProductList[cartItemIndex];
      num qty = isIncrease ? (cartItem.qty! + 1) : (cartItem.qty! - 1);
      num price = qty * (cartItem.currentItemPrice ?? 1);
      cartItem = cartItem.copyWith(qty: qty, price: price);
      if (cartItem.qty == 0) {
        cartProductList.removeWhere(
          (element) => element.productId.toString() == productId,
        );
      } else {
        cartProductList.removeWhere(
          (element) => element.productId.toString() == productId,
        );
        cartProductList.insert(cartItemIndex, cartItem);
      }
      List<String> carts = [];
      for (var cartModel in cartProductList) {
        carts.add(jsonEncode(cartModel.toJson()));
      }
      sharedPreferences.setStringList(_cart, carts);
    }

    return cartProductList;
  }
}
