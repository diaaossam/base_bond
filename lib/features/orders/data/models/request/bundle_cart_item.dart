import 'package:equatable/equatable.dart';

import '../../../../promotions/data/models/response/bundle_model.dart';

class BundleCartItem extends Equatable {
  final int promotionId;
  final int quantity;
  final BundleModel snapshot;
  final bool isSnapshotStale;

  BundleCartItem({
    required this.promotionId,
    required this.quantity,
    required BundleModel snapshot,
    this.isSnapshotStale = false,
  }) : snapshot = BundleModel.fromJson(
         _displaySnapshot(snapshot, promotionId),
       ) {
    if (promotionId < 1 || quantity < 1) {
      throw ArgumentError('Bundle identity and quantity must be positive');
    }
  }

  factory BundleCartItem.fromJson(Map<String, dynamic> json) {
    final id = _positiveInt(json['promotion_id']);
    final quantity = _positiveInt(json['quantity']);
    BundleModel snapshot;
    try {
      snapshot = BundleModel.fromJson(
        json['bundle'] as Map<String, dynamic>? ?? {},
      );
    } on TypeError {
      // Retain a valid selection even if its optional display snapshot is damaged.
      snapshot = BundleModel(id: id);
    }
    return BundleCartItem(
      promotionId: id,
      quantity: quantity,
      snapshot: snapshot,
      isSnapshotStale: true,
    );
  }

  static int _positiveInt(Object? value) {
    if (value is! num ||
        !value.isFinite ||
        value < 1 ||
        value != value.toInt()) {
      throw const FormatException('Invalid cached bundle identity or quantity');
    }
    return value.toInt();
  }

  BundleCartItem copyWith({int? quantity}) => BundleCartItem(
    promotionId: promotionId,
    quantity: quantity ?? this.quantity,
    snapshot: snapshot,
    isSnapshotStale: isSnapshotStale,
  );

  bool allowsQuantity(int value) {
    if (value < 1) return false;
    if (isSnapshotStale) return true;
    return (snapshot.availableUnits == null ||
            value <= snapshot.availableUnits!) &&
        (snapshot.maxApplicationsPerOrder == null ||
            value <= snapshot.maxApplicationsPerOrder!);
  }

  // Local display storage only; future quote serialization uses ID + quantity.
  Map<String, dynamic> toJson() => {
    'promotion_id': promotionId,
    'quantity': quantity,
    'bundle': _displaySnapshot(snapshot, promotionId),
  };

  static Map<String, dynamic> _displaySnapshot(BundleModel bundle, int id) => {
    'id': id,
    'title': bundle.title,
    'image': bundle.image,
    'price': bundle.price,
    'components': bundle.components
        .map((component) => component.toJson())
        .toList(),
    'available_units': bundle.availableUnits,
    'max_applications_per_order': bundle.maxApplicationsPerOrder,
    'per_customer_limit': bundle.perCustomerLimit,
    'is_exclusive': bundle.isExclusive,
    'combinable_with_coupons': bundle.combinableWithCoupons,
  };

  @override
  List<Object?> get props => [promotionId, quantity, snapshot, isSnapshotStale];
}
