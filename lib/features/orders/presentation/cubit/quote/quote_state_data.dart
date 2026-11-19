import 'dart:convert';

import 'package:equatable/equatable.dart';

import '../../../../../core/enum/deleivery_method.dart';
import '../../../../../core/services/network/error/failures.dart';
import '../../../data/models/request/order_quote_params.dart';
import '../../../data/models/response/order_quote_model.dart';
import '../../../data/models/response/quote_line_model.dart';
import '../cart/cart_state_data.dart';

enum QuotePhase {
  initial,
  guest,
  empty,
  debouncing,
  loading,
  ready,
  refreshing,
  stale,
  failure,
  rateLimited,
  unsupported,
}

class QuoteInput extends Equatable {
  final OrderQuoteParams params;
  final String identity;
  final String language;

  const QuoteInput._(this.params, this.identity, this.language);

  factory QuoteInput.fromCart(
    CartStateData cart, {
    required int sessionRevision,
    required String language,
    num? addressId,
    DeliveryMethod deliveryMethod = DeliveryMethod.home_delivery,
  }) {
    int integer(num? value) {
      if (value == null ||
          !value.isFinite ||
          value < 1 ||
          value != value.toInt()) {
        throw const FormatException('Invalid quote selection');
      }
      return value.toInt();
    }

    final items =
        cart.cartList
            .map(
              (item) => QuoteProductParams(
                productId: integer(item.productId),
                quantity: integer(item.qty),
              ),
            )
            .toList()
          ..sort((a, b) => a.productId.compareTo(b.productId));
    final bundles =
        cart.bundleCartList
            .map(
              (bundle) => QuoteBundleParams(
                promotionId: bundle.promotionId,
                quantity: bundle.quantity,
              ),
            )
            .toList()
          ..sort((a, b) => a.promotionId.compareTo(b.promotionId));
    final code = cart.couponCode?.trim();
    final params = OrderQuoteParams(
      items: items,
      bundles: bundles,
      couponCode: code == null || code.isEmpty ? null : code,
      addressId: addressId,
    );
    return QuoteInput._(
      params,
      jsonEncode({
        'session': sessionRevision,
        'language': language,
        'delivery': deliveryMethod.name,
        ...params.toJson(),
      }),
      language,
    );
  }

  @override
  List<Object?> get props => [identity];
}

class QuoteStateData extends Equatable {
  final QuotePhase phase;
  final QuoteInput? input;
  final OrderQuoteModel? quote;
  final String? quoteIdentity;
  final int revision;
  final Failure? failure;
  final DateTime? retryAt;

  const QuoteStateData({
    this.phase = QuotePhase.initial,
    this.input,
    this.quote,
    this.quoteIdentity,
    this.revision = 0,
    this.failure,
    this.retryAt,
  });

  bool get isCurrent =>
      phase == QuotePhase.ready &&
      quote != null &&
      input?.identity == quoteIdentity;
  bool get isStale => quote != null && !isCurrent;
  bool get isUpdating => [
    QuotePhase.debouncing,
    QuotePhase.loading,
    QuotePhase.refreshing,
  ].contains(phase);

  List<QuoteLineModel> productLines(num productId) => isCurrent
      ? quote!.lines
            .where(
              (line) => line.productId == productId && line.bundleId == null,
            )
            .toList()
      : const [];
  List<QuoteLineModel> bundleLines(num promotionId) => isCurrent
      ? quote!.lines.where((line) => line.bundleId == promotionId).toList()
      : const [];

  @override
  List<Object?> get props => [
    phase,
    input,
    quote,
    quoteIdentity,
    revision,
    failure,
    retryAt,
  ];
}
