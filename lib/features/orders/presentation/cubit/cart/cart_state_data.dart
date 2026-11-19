import '../../../data/models/request/bundle_cart_item.dart';
import 'package:bond/features/orders/data/models/request/cart_params.dart';
import 'package:bond/features/orders/data/models/response/coupon_model.dart';
import 'package:bond/features/orders/data/models/response/orders.dart';
import 'package:bond/features/orders/data/models/response/points_model.dart';
import 'package:equatable/equatable.dart';

class CartStateData extends Equatable {
  static const Object _unchanged = Object();
  final List<CartItem> cartList;
  final List<BundleCartItem> bundleCartList;

  bool get hasBundles => bundleCartList.isNotEmpty;
  bool get isEmpty => cartList.isEmpty && bundleCartList.isEmpty;
  int get bundleQuantityCount =>
      bundleCartList.fold(0, (count, bundle) => count + bundle.quantity);
  num get badgeCount => totalCount + bundleQuantityCount;
  final CouponModel? couponModel;
  final PointsModel? pointsModel;
  final Orders? orders;
  final String? couponCode;
  final double amount;
  final num totalCount;
  final double couponDiscount;
  final double pointDiscount;
  final bool isFreeDelivery;
  final AvailablePoints? availablePoints;

  const CartStateData({
    this.cartList = const [],
    this.bundleCartList = const [],
    this.couponModel,
    this.pointsModel,
    this.orders,
    this.couponCode,
    this.amount = 0.0,
    this.totalCount = 0,
    this.couponDiscount = 0.0,
    this.pointDiscount = 0.0,
    this.isFreeDelivery = false,
    this.availablePoints,
  });

  CartStateData copyWith({
    List<CartItem>? cartList,
    List<BundleCartItem>? bundleCartList,
    Object? couponModel = _unchanged,
    PointsModel? pointsModel,
    Orders? orders,
    Object? couponCode = _unchanged,
    double? amount,
    num? totalCount,
    double? couponDiscount,
    double? pointDiscount,
    bool? isFreeDelivery,
    AvailablePoints? availablePoints,
  }) {
    return CartStateData(
      cartList: cartList ?? this.cartList,
      bundleCartList: bundleCartList ?? this.bundleCartList,
      couponModel: identical(couponModel, _unchanged)
          ? this.couponModel
          : couponModel as CouponModel?,
      pointsModel: pointsModel ?? this.pointsModel,
      orders: orders ?? this.orders,
      couponCode: identical(couponCode, _unchanged)
          ? this.couponCode
          : couponCode as String?,
      amount: amount ?? this.amount,
      totalCount: totalCount ?? this.totalCount,
      couponDiscount: couponDiscount ?? this.couponDiscount,
      pointDiscount: pointDiscount ?? this.pointDiscount,
      isFreeDelivery: isFreeDelivery ?? this.isFreeDelivery,
      availablePoints: availablePoints ?? this.availablePoints,
    );
  }

  @override
  List<Object?> get props => [
    cartList,
    bundleCartList,
    couponModel,
    pointsModel,
    orders,
    couponCode,
    amount,
    totalCount,
    couponDiscount,
    pointDiscount,
    isFreeDelivery,
    availablePoints,
  ];
}
