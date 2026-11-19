import '../../confirmation/order_confirmation.dart';
import '../../confirmation/order_presentation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../../core/bloc/helper/base_state.dart';
import '../../../../../../core/enum/deleivery_method.dart';
import '../../../../../../core/enum/payment_type.dart';
import '../../../../../../core/extensions/app_localizations_extension.dart';
import '../../../../../../widgets/main_widget/app_text.dart';
import '../../../../../../widgets/main_widget/custom_button.dart';
import '../../../cubit/cart/cart_cubit.dart';
import '../../../cubit/checkout/checkout_cubit.dart';
import '../../../cubit/checkout/checkout_state_data.dart';
import '../../../cubit/quote/quote_cubit.dart';
import '../../../cubit/quote/quote_state_data.dart';

class PreviewCheckoutSection extends StatelessWidget {
  final num? addressId;
  final DeliveryMethod delivery;
  final PaymentType payment;
  final TextEditingController? notesController;
  const PreviewCheckoutSection({
    super.key,
    this.addressId,
    this.delivery = DeliveryMethod.home_delivery,
    this.payment = PaymentType.cash,
    this.notesController,
  });

  @override
  Widget build(BuildContext context) => SliverToBoxAdapter(
    child: BlocBuilder<CheckoutCubit, BaseState<CheckoutStateData>>(
      builder: (context, state) => BlocBuilder<QuoteCubit, BaseState<QuoteStateData>>(
        builder: (context, _) {
          final checkout = context.read<CheckoutCubit>();
          final quote = context.read<QuoteCubit>();
          final cart = context.read<CartCubit>();
          final data = state.data!;
          final l = context.localizations;
          // Presentation only: the existing success phase remains the sole trigger.
          if (data.phase == CheckoutPhase.success && data.order != null) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              child: OrderSurface(
                padding: EdgeInsets.zero,
                child: OrderConfirmation(
                  order: data.order!,
                  title: l.orderPlacedSuccess,
                  message: l.orderPlacedSuccess2,
                  notice: !data.cartCleared
                      ? OrderNotice(
                          text: l.checkoutCartRetained,
                          attention: true,
                        )
                      : null,
                  actions: OrderActionButton(
                    label: l.cart,
                    onPressed: checkout.finishReceipt,
                  ),
                ),
              ),
            );
          }
          final message = switch (data.phase) {
            CheckoutPhase.submitting => l.checkoutSubmitting,
            CheckoutPhase.reviewRequired => l.checkoutReviewPrices,
            CheckoutPhase.uncertain => l.checkoutUncertain,
            CheckoutPhase.paymentRecovery =>
              data.message ?? l.checkoutPaymentRecovery,
            CheckoutPhase.success => l.orderPlacedSuccess,
            _ => data.message,
          };
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            child: OrderSurface(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  OrderSectionHeading(
                    icon:
                        data.phase == CheckoutPhase.uncertain ||
                            data.phase == CheckoutPhase.paymentRecovery
                        ? Icons.info_outline_rounded
                        : Icons.lock_outline_rounded,
                    title: l.orderCheckoutTitle,
                    subtitle: l.checkoutInternalPreview,
                  ),
                  const SizedBox(height: 12),
                  if (payment == PaymentType.visa &&
                      quote.state.data?.quote?.total != 0)
                    AppText(text: l.checkoutCardBlocked, textSize: 11),
                  if (message != null)
                    OrderNotice(
                      text: message,
                      attention:
                          data.phase == CheckoutPhase.uncertain ||
                          data.phase == CheckoutPhase.paymentRecovery ||
                          data.phase == CheckoutPhase.failure,
                    ),
                  if (data.failure?.message != null &&
                      data.failure!.message != message)
                    AppText(text: data.failure!.message, textSize: 11),
                  if (data.order != null) ...[
                    const SizedBox(height: 16),
                    AppText(
                      text: '#${data.order!.orderNumber ?? data.order!.id}',
                      textSize: 12,
                    ),
                    if (data.order!.total != null)
                      AppText(
                        text:
                            '${data.order!.total} ${data.order!.currency ?? l.egp}',
                        textSize: 12,
                      ),
                    if (data.order!.paymentStatus != null)
                      AppText(text: data.order!.paymentStatus!, textSize: 11),
                    if (data.phase == CheckoutPhase.success &&
                        !data.cartCleared)
                      AppText(text: l.checkoutCartRetained, textSize: 11),
                  ],
                  if (data.phase == CheckoutPhase.submitting)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: LinearProgressIndicator(minHeight: 3),
                    ),
                  if (data.phase == CheckoutPhase.reviewRequired)
                    TextButton(
                      onPressed: quote.isCurrent
                          ? () => checkout.confirmReview(quote)
                          : null,
                      child: Text(l.checkoutConfirmPrices),
                    ),
                  if (data.phase == CheckoutPhase.success)
                    TextButton(
                      onPressed: checkout.finishReceipt,
                      child: Text(l.cart),
                    ),
                  if (![
                    CheckoutPhase.success,
                    CheckoutPhase.paymentRecovery,
                    CheckoutPhase.uncertain,
                  ].contains(data.phase))
                    CustomButton(
                      text: l.placeOrder,
                      isActive: checkout.canSubmit(
                        cart: cart,
                        quote: quote,
                        addressId: addressId,
                        delivery: delivery,
                        payment: payment,
                      ),
                      press: () => checkout.submit(
                        cart: cart,
                        quote: quote,
                        addressId: addressId,
                        delivery: delivery,
                        payment: payment,
                        notes: notesController?.text,
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    ),
  );
}
