import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../../core/bloc/helper/base_state.dart';
import '../../../../../core/enum/deleivery_method.dart';
import '../../../../../core/enum/payment_type.dart';
import '../../../../../core/enum/order_type.dart';
import '../../../../../core/utils/api_config.dart';
import '../../../../../generated/l10n.dart';
import '../../../data/models/request/promotion_order_params.dart';
import '../../../data/models/response/orders.dart';
import '../../../data/repositories/order_repository_impl.dart';
import '../cart/cart_cubit.dart';
import '../quote/quote_cubit.dart';
import 'checkout_state_data.dart';

/// Submission state only; QuoteCubit is the sole pricing/freshness authority.
/// Owned by CartCubit so leaving/recreating the cart screen cannot unlock a POST.
class CheckoutCubit extends Cubit<BaseState<CheckoutStateData>> {
  static const pendingKey = 'promotion_checkout_pending';
  final OrderRepositoryImpl repository;
  final SharedPreferences preferences;
  Timer? _retryTimer;
  bool _busy = false;
  (String?, bool?) _session = (ApiConfig.userToken, ApiConfig.isGuest);

  CheckoutCubit(this.repository, this.preferences)
    : super(
        BaseState.initial(
          data: CheckoutStateData(
            phase: preferences.containsKey(pendingKey)
                ? CheckoutPhase.uncertain
                : CheckoutPhase.idle,
          ),
        ),
      ) {
    ApiConfig.changes.addListener(_sessionChanged);
  }

  void _sessionChanged() {
    final next = (ApiConfig.userToken, ApiConfig.isGuest);
    if (next == _session) return;
    _session = next;
    _retryTimer?.cancel();
    // Never display the previous account's order or error details.
    _emit(
      CheckoutStateData(
        phase: _busy || preferences.containsKey(pendingKey)
            ? CheckoutPhase.uncertain
            : CheckoutPhase.idle,
      ),
    );
  }

  bool canSubmit({
    required CartCubit cart,
    required QuoteCubit quote,
    required num? addressId,
    required DeliveryMethod delivery,
    PaymentType payment = PaymentType.cash,
  }) {
    final data = state.data!;
    final input = quote.state.data?.input;
    final coupon = quote.state.data?.quote?.coupon;
    return !kReleaseMode &&
        cart.quotePreviewActive &&
        !_busy &&
        !isClosed &&
        !data.blocksSubmission &&
        !preferences.containsKey(pendingKey) &&
        (data.retryAt == null || !DateTime.now().isBefore(data.retryAt!)) &&
        ApiConfig.isGuest == false &&
        ApiConfig.userToken?.isNotEmpty == true &&
        !cart.isEmpty &&
        cart.bundleSelectionsLoaded &&
        quote.isCurrent &&
        quote.state.data!.quote!.itemsTotal.isFinite &&
        quote.state.data!.quote!.itemsTotal >= 0 &&
        (payment == PaymentType.cash || quote.state.data!.quote!.total == 0) &&
        quote.isBoundTo(cart) &&
        delivery == DeliveryMethod.home_delivery &&
        addressId != null &&
        addressId.isFinite &&
        addressId > 0 &&
        addressId == addressId.toInt() &&
        input?.params.addressId == addressId &&
        input?.params.couponCode == cart.couponCode?.trim() &&
        (input?.params.couponCode == null ||
            (coupon?.valid == true &&
                coupon?.code == input?.params.couponCode));
  }

  void confirmReview(QuoteCubit quote) {
    if (state.data!.phase == CheckoutPhase.reviewRequired && quote.isCurrent) {
      _emit(const CheckoutStateData());
    }
  }

  void finishReceipt() {
    if (state.data!.phase == CheckoutPhase.success &&
        !preferences.containsKey(pendingKey)) {
      _emit(const CheckoutStateData());
    }
  }

  Future<void> submit({
    required CartCubit cart,
    required QuoteCubit quote,
    required num? addressId,
    required DeliveryMethod delivery,
    required PaymentType payment,
    String? notes,
  }) async {
    if (!canSubmit(
      cart: cart,
      quote: quote,
      addressId: addressId,
      delivery: delivery,
      payment: payment,
    )) {
      return;
    }
    final quoted = quote.state.data!;
    final params = PromotionOrderParams(
      selections: quoted.input!.params,
      payment: payment,
      expectedItemsTotal: quoted.quote!.itemsTotal,
      notes: notes,
    );
    final revision = cart.purchasingRevision;
    final session = (ApiConfig.userToken, ApiConfig.isGuest);
    final quoteRevision = quoted.revision;
    _busy =
        true; // Synchronous lock before the first await, including double taps.
    _emit(const CheckoutStateData(phase: CheckoutPhase.submitting));
    try {
      // This is a recovery marker, never a persisted quote or an automatic retry job.
      if (!await preferences.setBool(pendingKey, true)) {
        _emit(
          CheckoutStateData(
            phase: CheckoutPhase.failure,
            message: S.current.checkoutStorageFailure,
          ),
        );
        return;
      }
      // Inputs/auth can change while the marker is being saved. No POST in that case.
      if (!cart.quotePreviewActive ||
          isClosed ||
          session != (ApiConfig.userToken, ApiConfig.isGuest) ||
          revision != cart.purchasingRevision ||
          !quote.isCurrent ||
          quoteRevision != quote.state.data!.revision ||
          quote.state.data!.input != quoted.input) {
        await preferences.remove(pendingKey);
        _emit(const CheckoutStateData(phase: CheckoutPhase.reviewRequired));
        return;
      }
      final result = await repository.placePromotionOrder(params: params);
      if (isClosed) return;
      if (session != (ApiConfig.userToken, ApiConfig.isGuest)) {
        _emit(const CheckoutStateData(phase: CheckoutPhase.uncertain));
        return;
      }
      await result.fold<Future<void>>(
        (failure) async {
          final status = failure.statusCode;
          if (![400, 401, 403, 404, 405, 409, 422, 429].contains(status)) {
            _emit(
              CheckoutStateData(
                phase: CheckoutPhase.uncertain,
                failure: failure,
              ),
            );
            return;
          }
          await preferences.remove(pendingKey);
          if (session != (ApiConfig.userToken, ApiConfig.isGuest)) return;
          if (failure.domainCode == 'pricing_changed' ||
              failure.domainCode == 'coupon_not_combinable') {
            if (failure.domainCode == 'coupon_not_combinable') {
              _emit(
                const CheckoutStateData(phase: CheckoutPhase.reviewRequired),
              );
              cart.deleteCoupon();
            }
            quote.retry();
            _emit(
              CheckoutStateData(
                phase: CheckoutPhase.reviewRequired,
                failure: failure,
                message: failure.message,
              ),
            );
          } else {
            // The bundle error contract has no affected ID. Keep all selections and
            // let the customer explicitly remove an unavailable/conflicting bundle.
            if (failure.domainCode == 'bundle_unavailable' ||
                failure.domainCode == 'bundle_not_combinable' ||
                status == 401) {
              quote.invalidate();
            }
            final retryAt = status == 429
                ? DateTime.now().add(
                    failure.retryAfter != null &&
                            failure.retryAfter! > Duration.zero
                        ? failure.retryAfter!
                        : const Duration(seconds: 60),
                  )
                : null;
            _emit(
              CheckoutStateData(
                phase: CheckoutPhase.failure,
                failure: failure,
                message: failure.message,
                retryAt: retryAt,
              ),
            );
            if (retryAt != null) {
              _retryTimer?.cancel();
              _retryTimer = Timer(retryAt.difference(DateTime.now()), () {
                if (!isClosed && state.data!.retryAt == retryAt) {
                  _emit(
                    CheckoutStateData(
                      phase: CheckoutPhase.failure,
                      failure: failure,
                      message: failure.message,
                    ),
                  );
                }
              });
            }
          }
        },
        (order) async {
          // A malformed 200 may already have created an order: do not allow another POST.
          if (!_validCreatedOrder(order)) {
            _emit(
              CheckoutStateData(phase: CheckoutPhase.uncertain, order: order),
            );
            return;
          }
          // Payment is classified exclusively from the created response. No trusted
          // verification/callback contract exists, so positive card orders stay here.
          if (order.paymentMethod != 'cash' ||
              !['unpaid', 'paid'].contains(order.paymentStatus) ||
              order.checkoutUrl?.trim().isNotEmpty == true) {
            _emit(
              CheckoutStateData(
                phase: CheckoutPhase.paymentRecovery,
                order: order,
                message: validCheckoutUrl(order.checkoutUrl)
                    ? S.current.checkoutPaymentRecovery
                    : S.current.checkoutPaymentUrlMissing,
              ),
            );
            return;
          }
          final cleared = await cart.clearQuotedPurchase(
            revision: revision,
            session: session,
          );
          await preferences.remove(pendingKey);
          if (session != (ApiConfig.userToken, ApiConfig.isGuest)) return;
          _emit(
            CheckoutStateData(
              phase: CheckoutPhase.success,
              order: order,
              cartCleared: cleared,
            ),
          );
        },
      );
    } catch (_) {
      // Includes parsing/transport exceptions after dispatch; never retry an uncertain POST.
      _emit(const CheckoutStateData(phase: CheckoutPhase.uncertain));
    } finally {
      _busy = false;
    }
  }

  bool _validCreatedOrder(Orders order) =>
      order.id != null &&
      order.id! > 0 &&
      order.total != null &&
      order.total!.isFinite &&
      order.total! >= 0 &&
      order.paymentMethod != null &&
      order.paymentStatus != null &&
      order.status != null &&
      order.status != OrderType.canceled &&
      order.status != OrderType.returns;

  static bool validCheckoutUrl(String? value) {
    final uri = Uri.tryParse(value ?? '');
    return uri != null &&
        uri.scheme == 'https' &&
        uri.host.isNotEmpty &&
        uri.userInfo.isEmpty &&
        !RegExp(r'\s').hasMatch(value ?? '');
  }

  void _emit(CheckoutStateData data) {
    if (isClosed) return;
    emit(
      BaseState(
        status: data.phase == CheckoutPhase.submitting
            ? BaseStatus.loading
            : data.phase == CheckoutPhase.failure
            ? BaseStatus.failure
            : BaseStatus.success,
        data: data,
        error: data.failure,
      ),
    );
  }

  @override
  Future<void> close() async {
    _retryTimer?.cancel();
    ApiConfig.changes.removeListener(_sessionChanged);
    await super.close();
  }
}
