import '../quote/preview_checkout_section.dart';
import '../../../cubit/checkout/checkout_cubit.dart';
import '../../../cubit/checkout/checkout_state_data.dart';
import '../quote/quote_line_prices.dart';
import '../../../cubit/quote/quote_cubit.dart';
import 'bundle_cart_item_design.dart';
import 'package:bond/widgets/main_widget/app_text.dart';
import 'package:auto_route/auto_route.dart';
import 'package:bond/core/bloc/helper/base_state.dart';
import 'package:bond/core/enum/deleivery_method.dart';
import 'package:bond/core/extensions/app_localizations_extension.dart';
import 'package:bond/core/services/caching/common_caching.dart';
import 'package:bond/core/utils/app_constant.dart';
import 'package:bond/core/utils/app_size.dart';
import 'package:bond/features/app/data/models/branches_model.dart';
import 'package:bond/features/orders/order_helper.dart';
import 'package:bond/features/orders/presentation/cubit/cart/cart_cubit.dart';
import 'package:bond/features/orders/presentation/cubit/cart/cart_state_data.dart';
import 'package:bond/widgets/loading/loading_widget.dart';
import 'package:bond/widgets/main_widget/custom_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:bond/config/router/app_router.gr.dart';
import '../../../../../../core/enum/payment_type.dart';
import '../../../../../../core/utils/api_config.dart';
import '../../../../../location/data/models/response/my_address.dart';
import '../../../../../settings/presentation/widgets/settings_helper.dart';
import '../../../../data/models/request/cart_params.dart';
import '../../../../data/models/response/orders.dart';
import 'cart_item_design.dart';
import '../delivery/cart_location_design.dart';
import 'cart_note_design.dart';
import '../payment/discount_design.dart';
import 'empty_cart_design.dart';
import '../payment/payment_type.dart';
import '../payment/price_cart_design.dart';

class CartBody extends StatefulWidget {
  final bool quotePreviewEnabled;
  const CartBody({super.key, this.quotePreviewEnabled = false});

  @override
  State<CartBody> createState() => _CartBodyState();
}

class _CartBodyState extends State<CartBody> with TickerProviderStateMixin {
  PaymentType paymentType = PaymentType.cash;
  TextEditingController note = .new();

  MyAddress? defaultAddress;
  BranchesModel? selectedBranch;
  DeliveryMethod deliveryMethod = DeliveryMethod.home_delivery;
  (String?, bool?)? _session;

  @override
  void initState() {
    super.initState();
    if (widget.quotePreviewEnabled) {
      _session = (ApiConfig.userToken, ApiConfig.isGuest);
      ApiConfig.changes.addListener(_configurationChanged);
    }
    Future.microtask(() {
      if (!mounted) return;
      defaultAddress = CommonCaching.defaultAddress;
      _updateQuoteContext();
      context.read<CartCubit>().getCartData();
    });
  }

  void _updateQuoteContext() {
    if (widget.quotePreviewEnabled) {
      context.read<QuoteCubit>().setContext(
        addressId: defaultAddress?.id,
        deliveryMethod: deliveryMethod,
      );
    }
  }

  void _configurationChanged() {
    final session = (ApiConfig.userToken, ApiConfig.isGuest);
    if (!mounted || session == _session) return;
    _session = session;
    setState(() => defaultAddress = CommonCaching.defaultAddress);
    _updateQuoteContext();
  }

  @override
  void dispose() {
    ApiConfig.changes.removeListener(_configurationChanged);
    note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.quotePreviewEnabled) {
      return BlocBuilder<CheckoutCubit, BaseState<CheckoutStateData>>(
        builder: (context, checkoutState) {
          final phase = checkoutState.data!.phase;
          if ([
            CheckoutPhase.success,
            CheckoutPhase.uncertain,
            CheckoutPhase.paymentRecovery,
          ].contains(phase)) {
            return CustomScrollView(slivers: [PreviewCheckoutSection()]);
          }
          return AbsorbPointer(
            absorbing: phase == CheckoutPhase.submitting,
            child: _buildCart(context),
          );
        },
      );
    }
    return _buildCart(context);
  }

  Widget _buildCart(BuildContext context) {
    return BlocConsumer<CartCubit, BaseState<CartStateData>>(
      listener: (context, state) {
        if (state.isFailure) {
          AppConstant.showCustomSnakeBar(
            context,
            state.error.toString(),
            false,
          );
        } else if (state.isSuccess && state.identifier == "placeOrder") {
          _handlePlacedOrder(state.data?.orders ?? Orders());
        }
      },
      builder: (context, state) {
        final bloc = context.read<CartCubit>();
        if (state.isLoading && (!widget.quotePreviewEnabled || bloc.isEmpty)) {
          return const LoadingWidget();
        }
        if (bloc.isEmpty) {
          return const EmptyCartDesign();
        }
        return Scaffold(
          body: RefreshIndicator(
            onRefresh: () async {
              await bloc.getCartData();
              if (context.mounted && widget.quotePreviewEnabled) {
                context.read<QuoteCubit>().retry();
              }
            },
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.only(top: 8.h, left: 10, right: 10),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      childCount: bloc.cartList.length,
                      (context, index) => CartItemDesign(
                        key: ValueKey(
                          'product:${bloc.cartList[index].productId}',
                        ),
                        onDelete: (p0) {
                          bloc.deleteItemFromCart(id: p0.productId.toString());
                        },
                        cartItem: bloc.cartList[index],
                        quotePreviewEnabled: widget.quotePreviewEnabled,
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.symmetric(horizontal: 10.w),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      childCount: bloc.bundleCartList.length,
                      (context, index) {
                        final item = bloc.bundleCartList[index];
                        return BundleCartItemDesign(
                          key: ValueKey('bundle:${item.promotionId}'),
                          item: item,
                          showReferencePrice: !widget.quotePreviewEnabled,
                          pricing: widget.quotePreviewEnabled
                              ? QuoteLinePrices(
                                  bundleId: item.promotionId,
                                  titles: {
                                    for (final component
                                        in item.snapshot.components)
                                      if (component.productId != null &&
                                          component.title != null)
                                        component.productId!: component.title!,
                                  },
                                )
                              : null,
                          onRemove: () =>
                              bloc.removeBundle(promotionId: item.promotionId),
                          onIncrease: () => bloc.setBundleQuantity(
                            promotionId: item.promotionId,
                            isIncrease: true,
                          ),
                          onDecrease: () => bloc.setBundleQuantity(
                            promotionId: item.promotionId,
                            isIncrease: false,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                SliverToBoxAdapter(child: SizedBox(height: 12.h)),
                if (bloc.hasBundles && !widget.quotePreviewEnabled)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: screenPadding(),
                      child: AppText(
                        text: context.localizations.bundleCheckoutPending,
                        maxLines: 4,
                      ),
                    ),
                  )
                else
                  PriceCartDesign(
                    myAddress: defaultAddress,
                    deliveryMethod: deliveryMethod,
                    quotePreviewEnabled: widget.quotePreviewEnabled,
                  ),
                if (!bloc.hasBundles || widget.quotePreviewEnabled) ...[
                  DiscountDesign(
                    quotePreviewEnabled: widget.quotePreviewEnabled,
                  ),
                  CartNoteDesign(note: note),
                  CartLocationDesign(
                    deliveryMethod: deliveryMethod,
                    onDeleiveryMethod: (data) {
                      setState(() {
                        deliveryMethod = data;
                      });
                      _updateQuoteContext();
                    },
                    defaultAddress: defaultAddress,
                    onAddressChanged: (data) {
                      final previousId = defaultAddress?.id;
                      setState(() => defaultAddress = data);
                      _updateQuoteContext();
                      if (widget.quotePreviewEnabled && previousId == data.id) {
                        context.read<QuoteCubit>().retry();
                      }
                    },
                    selectedBranch: selectedBranch,
                    onBranchChanged: (branch) =>
                        setState(() => selectedBranch = branch),
                  ),
                  PaymentTypeDesign(
                    payment: (p0) => setState(() => paymentType = p0),
                  ),
                ],
                if (widget.quotePreviewEnabled)
                  PreviewCheckoutSection(
                    addressId: defaultAddress?.id,
                    delivery: deliveryMethod,
                    payment: paymentType,
                    notesController: note,
                  )
                else
                  SliverPadding(
                    padding: screenPadding(),
                    sliver: SliverToBoxAdapter(
                      child: CustomButton(
                        text: context.localizations.placeOrder,
                        isActive:
                            !bloc.hasBundles && !widget.quotePreviewEnabled,
                        press: () {
                          if (widget.quotePreviewEnabled) return;
                          if (bloc.hasBundles) {
                            AppConstant.showCustomSnakeBar(
                              context,
                              context.localizations.bundleCheckoutPending,
                              false,
                            );
                            return;
                          }
                          if (ApiConfig.isGuest == true) {
                            SettingsHelper().showGuestDialog(context);
                            return;
                          }

                          if (defaultAddress == null &&
                              deliveryMethod == DeliveryMethod.home_delivery) {
                            AppConstant.showCustomSnakeBar(
                              context,
                              context.localizations.pleaseSelectAddress,
                              false,
                            );
                            return;
                          }
                          if (deliveryMethod ==
                                  DeliveryMethod.pharmacy_pickup &&
                              selectedBranch?.id == null) {
                            AppConstant.showCustomSnakeBar(
                              context,
                              context.localizations.choosePharmacyBranch,
                              false,
                            );
                            return;
                          }
                          bloc.placeOrder(
                            cart: CartParams(
                              pointsId: bloc.availablePoints?.id,
                              discountCode: bloc.couponCode,
                              note: note.text,
                              addressId:
                                  deliveryMethod == DeliveryMethod.home_delivery
                                  ? defaultAddress?.id
                                  : null,
                              items: bloc.cartList,
                              deliveryMethod: deliveryMethod,
                              paymentType: paymentType,
                              pharmacyBranchId:
                                  deliveryMethod ==
                                      DeliveryMethod.pharmacy_pickup
                                  ? selectedBranch?.id
                                  : null,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _handlePlacedOrder(Orders order) async {
    if (!mounted) return;

    if (paymentType == PaymentType.visa) {
      final checkoutUrl = order.checkoutUrl?.trim();
      final checkoutUri = checkoutUrl == null
          ? null
          : Uri.tryParse(checkoutUrl);
      if (checkoutUrl == null ||
          checkoutUrl.isEmpty ||
          checkoutUri == null ||
          !checkoutUri.hasScheme ||
          !{'http', 'https'}.contains(checkoutUri.scheme.toLowerCase())) {
        AppConstant.showCustomSnakeBar(
          context,
          context.localizations.somethingWentWrong,
          false,
        );
        return;
      }

      final paymentSuccessful = await context.router.push<bool>(
        PaymentRoute(checkoutUrl: checkoutUrl),
      );
      if (!mounted || paymentSuccessful != true) return;

      await context.read<CartCubit>().clearCartOptimistically();
      if (!mounted) return;
      await OrderHelper().showSuccessOrderDialog(
        context: context,
        order: order,
        paymentSuccessful: true,
      );
      return;
    }

    await context.read<CartCubit>().clearCartOptimistically();
    if (!mounted) return;
    await OrderHelper().showSuccessOrderDialog(context: context, order: order);
  }
}
