import 'quote_promotion_model.dart';
import 'package:bond/core/enum/deleivery_method.dart';
import 'package:bond/features/app/data/models/branches_model.dart';
import 'package:bond/core/enum/order_type.dart';
import 'package:bond/core/enum/payment_type.dart';
import 'package:bond/features/location/data/models/response/my_address.dart';
import 'package:bond/features/product/data/models/response/product_model.dart';

class Orders {
  Orders({
    this.id,
    this.orderNumber,
    this.status,
    this.address,
    this.addressData,
    this.deliveryWay,
    this.pharmacyBranch,
    this.pharmacyBranchId,
    this.couponCode,
    this.subtotal,
    this.discountAmount,
    this.total,
    this.notes,
    this.items,
    this.createdAt,
    this.updatedAt,
    this.shippingPrice,
    this.checkoutUrl,
    this.paymentType,
    this.paymentMethod,
    this.paymentStatus,
    this.paidAt,
    this.currency,
    this.couponDiscountAmount,
    this.promotionDiscountAmount,
    this.promotions = const [],
  });

  Orders.fromJson(dynamic json) {
    id = json['id'];
    orderNumber = json['order_number'];
    status = json['status'] == null
        ? null
        : handleStringToOrderType(code: json['status']);
    address = json['address'];
    addressData = json['address_data'] != null
        ? MyAddress.fromJson(json['address_data'])
        : null;
    final way = json['delivery_way'];
    deliveryWay = way is String ? way : null;
    pharmacyBranchId = json['pharmacy_branch_id'];
    final branch = json['pharmacy_branch'];
    pharmacyBranch = branch is Map ? BranchesModel.fromJson(branch) : null;
    couponCode = json['coupon_code'];
    subtotal = json['subtotal'];
    discountAmount = json['discount_amount'];
    shippingPrice = json['shipping_price'];
    total = json['total'];
    notes = json['notes'];
    if (json['items'] != null) {
      items = [];
      json['items'].forEach((v) {
        items?.add(Items.fromJson(v));
      });
    }
    createdAt = DateTime.tryParse(json['created_at']?.toString() ?? '');
    updatedAt = DateTime.tryParse(json['updated_at']?.toString() ?? '');
    checkoutUrl = json['checkout_url'];
    paymentMethod = json['payment_method'];
    paymentStatus = json['payment_status'];
    paidAt = DateTime.tryParse(json['paid_at']?.toString() ?? '');
    currency = json['currency'];
    couponDiscountAmount = json['coupon_discount_amount'];
    promotionDiscountAmount = json['promotion_discount_amount'];
    promotions = (json['promotions'] as List? ?? [])
        .map(
          (value) =>
              QuotePromotionModel.fromJson(value as Map<String, dynamic>),
        )
        .toList();
    paymentType = json['payment_method'] != null
        ? handleToPaymentEnum(json: json['payment_method'])
        : null;
  }

  String? paymentMethod;
  String? paymentStatus;
  DateTime? paidAt;
  String? currency;
  num? couponDiscountAmount;
  num? promotionDiscountAmount;
  List<QuotePromotionModel> promotions = const [];
  num? id;
  String? orderNumber;
  OrderType? status;
  String? address;
  MyAddress? addressData;
  String? deliveryWay;
  BranchesModel? pharmacyBranch;
  num? pharmacyBranchId;

  DeliveryMethod? get deliveryMethod {
    final way = deliveryWay?.trim();
    if (way != null && way.isNotEmpty) {
      for (final method in DeliveryMethod.values) {
        if (method.name == way) return method;
      }
      return null;
    }
    // Older responses may omit delivery_way. Prefer branch identity over an
    // unrelated saved address, and leave missing delivery data unknown.
    if (_hasPickupBranch) return DeliveryMethod.pharmacy_pickup;
    if (customerAddress != null) return DeliveryMethod.home_delivery;
    return null;
  }

  bool get _hasPickupBranch {
    final branch = pharmacyBranch;
    return pharmacyBranchId != null ||
        branch?.id != null ||
        branch?.title?.trim().isNotEmpty == true ||
        branch?.address?.trim().isNotEmpty == true;
  }

  String? get customerAddress {
    final direct = address?.trim();
    if (direct != null && direct.isNotEmpty) return direct;
    final saved = addressData?.address?.trim();
    if (saved != null && saved.isNotEmpty) return saved;
    final street = addressData?.streetAddress?.trim();
    if (street != null && street.isNotEmpty) return street;
    return null;
  }

  String? get branchName {
    final title = pharmacyBranch?.title?.trim();
    if (title == null || title.isEmpty) return null;
    return title;
  }

  String? get branchAddress {
    final value = pharmacyBranch?.address?.trim();
    if (value == null || value.isEmpty) return null;
    return value;
  }

  String? get deliveryAddress => switch (deliveryMethod) {
    DeliveryMethod.pharmacy_pickup => branchAddress,
    DeliveryMethod.home_delivery => customerAddress,
    null => null,
  };
  String? couponCode;
  String? checkoutUrl;
  num? subtotal;
  num? discountAmount;
  num? shippingPrice;
  num? total;
  String? notes;
  List<Items>? items;
  DateTime? createdAt;
  DateTime? updatedAt;
  PaymentType? paymentType;

  static List<Orders> fromJsonList(Map<String, dynamic> response) {
    final List<dynamic> dataList = response['data'] as List<dynamic>;
    return dataList
        .map((item) => Orders.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}

class Items {
  Items({
    this.id,
    this.product,
    this.quantity,
    this.unitPrice,
    this.totalPrice,
    this.discountAmount,
    this.bundle,
  });

  Items.fromJson(dynamic json) {
    id = json['id'];
    product = json['product'] != null
        ? ProductModel.fromJson(json: json['product'], isRemote: true)
        : null;
    quantity = json['quantity'];
    unitPrice = json['unit_price'];
    totalPrice = json['total_price'];
    discountAmount = json['discount_amount'];
    bundle = json['bundle'] == null
        ? null
        : OrderBundleModel.fromJson(json['bundle']);
  }

  num? id;
  ProductModel? product;
  num? quantity;
  num? unitPrice;
  num? totalPrice;
  num? discountAmount;
  OrderBundleModel? bundle;
}

/// Order responses expose only identity/title, not a complete catalog bundle.
class OrderBundleModel {
  final num? id;
  final String? title;
  const OrderBundleModel({this.id, this.title});
  factory OrderBundleModel.fromJson(Map<String, dynamic> json) =>
      OrderBundleModel(id: json['id'] as num?, title: json['title'] as String?);
}
