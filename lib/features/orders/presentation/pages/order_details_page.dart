import 'package:bond/core/utils/price_formatter.dart';
import 'package:animate_do/animate_do.dart';
import 'package:auto_route/auto_route.dart';
import 'package:bond/core/bloc/helper/base_state.dart';
import 'package:bond/core/enum/order_type.dart';
import 'package:bond/core/extensions/app_localizations_extension.dart';
import 'package:bond/core/extensions/color_extensions.dart';
import 'package:bond/core/utils/app_constant.dart';
import 'package:bond/core/utils/app_size.dart';
import 'package:bond/features/orders/data/models/response/orders.dart';
import 'package:bond/features/orders/presentation/cubit/order_details_cubit.dart';
import 'package:bond/features/orders/presentation/widgets/order_details/order_details_app_bar.dart';
import 'package:bond/features/orders/presentation/widgets/order_details/order_product_list.dart';
import 'package:bond/features/orders/presentation/widgets/order_details/order_status_timeline.dart';
import 'package:bond/widgets/main_widget/app_text.dart';
import 'package:bond/widgets/main_widget/custom_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../config/dependencies/injectable_dependencies.dart';
import '../widgets/order_details/confirm_cancel_dialog.dart';
import '../widgets/order_details/details_background.dart';
import '../widgets/order_details/order_details_info.dart';

@RoutePage()
class OrderDetailsPage extends StatefulWidget {
  final Orders order;

  const OrderDetailsPage({super.key, required this.order});

  @override
  State<OrderDetailsPage> createState() => _OrderDetailsPageState();
}

class _OrderDetailsPageState extends State<OrderDetailsPage>
    with TickerProviderStateMixin {
  late AnimationController _headerController;
  late ScrollController _scrollController;
  late final OrderDetailsCubit _cubit;
  double _headerOpacity = 1.0;

  @override
  void initState() {
    super.initState();
    _cubit = sl<OrderDetailsCubit>()..open(widget.order);
    _headerController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);
    _headerController.forward();
  }

  void _onScroll() {
    final offset = _scrollController.offset;
    final newOpacity = (1 - (offset / 150)).clamp(0.0, 1.0);
    if (newOpacity != _headerOpacity) {
      setState(() => _headerOpacity = newOpacity);
    }
  }

  @override
  void didUpdateWidget(covariant OrderDetailsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.order.id != widget.order.id) {
      _cubit.open(widget.order);
    }
  }

  @override
  void dispose() {
    _headerController.dispose();
    _scrollController.dispose();
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: Scaffold(
        body: BlocBuilder<OrderDetailsCubit, BaseState<String>>(
          buildWhen: (previous, current) =>
              current.identifier == OrderDetailsCubit.detailsRequest ||
              previous.identifier == OrderDetailsCubit.detailsRequest,
          builder: (context, state) {
            final cubit = context.read<OrderDetailsCubit>();
            final order = cubit.order ?? widget.order;
            return Stack(
              children: [
                OrderDetailsBackground(),
                RefreshIndicator(
                  onRefresh: () =>
                      cubit.load(id: order.id?.toInt() ?? 0, force: true),
                  child: CustomScrollView(
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics(),
                    ),
                    slivers: [
                      OrderDetailsAppBar(orders: order),
                      SliverToBoxAdapter(
                        child: _OrderDetailsSourceBanner(state: state),
                      ),
                      SliverToBoxAdapter(
                        child: FadeInUp(
                          duration: const Duration(milliseconds: 500),
                          delay: const Duration(milliseconds: 200),
                          from: 30,
                          child: OrderDetailsInfo(orders: order),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: FadeInUp(
                          duration: const Duration(milliseconds: 500),
                          delay: const Duration(milliseconds: 300),
                          from: 30,
                          child: Container(
                            margin: EdgeInsets.symmetric(horizontal: 6.w),
                            padding: EdgeInsets.all(10.w),
                            decoration: BoxDecoration(
                              color: context.colorScheme.surface,
                              borderRadius: BorderRadius.circular(24.r),
                              boxShadow: [
                                BoxShadow(
                                  color: context.colorScheme.primary.withValues(
                                    alpha: 0.08,
                                  ),
                                  blurRadius: 30,
                                  spreadRadius: 0,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: OrderStatusTimeline(
                              currentStatus: order.status ?? OrderType.pending,
                            ),
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: FadeInUp(
                          duration: const Duration(milliseconds: 500),
                          delay: const Duration(milliseconds: 400),
                          from: 20,
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(
                              20.w,
                              24.h,
                              20.w,
                              16.h,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 4.w,
                                  height: 20.h,
                                  decoration: BoxDecoration(
                                    color: context.colorScheme.primary,
                                    borderRadius: BorderRadius.circular(2.r),
                                  ),
                                ),
                                12.horizontalSpace,
                                AppText.title(
                                  text: context.localizations.products,
                                  textSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                                const Spacer(),
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 12.w,
                                    vertical: 6.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: context.colorScheme.primary
                                        .withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(20.r),
                                  ),
                                  child: AppText(
                                    text: '${order.items?.length ?? 0}',
                                    textSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: context.colorScheme.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      OrderProductList(
                        items: order.items ?? [],
                        orderId: order.id ?? 0,
                        orderStatus: order.status,
                      ),
                      SliverToBoxAdapter(
                        child: _buildOrderSummary(context, order),
                      ),
                      SliverToBoxAdapter(child: SizedBox(height: 20.h)),
                      if (order.status == OrderType.pending)
                        BlocConsumer<OrderDetailsCubit, BaseState<String>>(
                          listenWhen: (previous, current) =>
                              current.identifier == 'request',
                          listener: (context, state) {
                            if (state.isSuccess) {
                              AppConstant.showCustomSnakeBar(
                                context,
                                state.data,
                                true,
                              );
                            }
                          },
                          builder: (context, state) {
                            return SliverPadding(
                              padding: screenPadding(),
                              sliver: SliverToBoxAdapter(
                                child: CustomButton(
                                  backgroundColor: context.colorScheme.error,
                                  text: context.localizations.cancelOrder,
                                  press: () => ConfirmCancelOrderDialog.show(
                                    context,
                                    onConfirm: () {
                                      context
                                          .read<OrderDetailsCubit>()
                                          .cancelOrder(id: order.id ?? 0);
                                    },
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      SliverToBoxAdapter(child: SizedBox(height: 40.h)),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildOrderSummary(BuildContext context, Orders order) {
    return FadeInUp(
      duration: const Duration(milliseconds: 500),
      delay: const Duration(milliseconds: 600),
      from: 30,
      child: Container(
        margin: EdgeInsets.fromLTRB(16.w, 24.h, 16.w, 0),
        padding: EdgeInsets.all(20.w),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              context.colorScheme.primary.withValues(alpha: 0.05),
              context.colorScheme.primary.withValues(alpha: 0.02),
            ],
          ),
          borderRadius: BorderRadius.circular(24.r),
          border: Border.all(
            color: context.colorScheme.primary.withValues(alpha: 0.1),
          ),
        ),
        child: Column(
          children: [
            // Title
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(10.w),
                  decoration: BoxDecoration(
                    color: context.colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Icon(
                    Icons.receipt_outlined,
                    color: context.colorScheme.primary,
                    size: 20.sp,
                  ),
                ),
                12.horizontalSpace,
                AppText.title(
                  text: context.localizations.invoice,
                  textSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ],
            ),
            20.verticalSpace,
            // Subtotal
            _buildSummaryRow(
              context,
              title: context.localizations.total,
              value:
                  '${formatPrice(order.subtotal)} ${context.localizations.egp}',
            ),
            12.verticalSpace,
            if ((order.discountAmount ?? 0) > 0) ...[
              _buildSummaryRow(
                context,
                title: context.localizations.discount,
                value:
                    '-${formatPrice(order.discountAmount)} ${context.localizations.egp}',
                valueColor: context.colorScheme.tertiary,
              ),
              12.verticalSpace,
            ],
            _buildSummaryRow(
              context,
              title: context.localizations.shippingCost,
              value: order.shippingPrice != null && order.shippingPrice != 0
                  ? '${formatPrice(order.shippingPrice)} ${context.localizations.egp}'
                  : context.localizations.freeDeleivery,
              valueColor: context.colorScheme.tertiary,
            ),
            16.verticalSpace,
            // Divider
            Container(
              height: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.transparent,
                    context.colorScheme.primary.withValues(alpha: 0.2),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
            16.verticalSpace,
            // Total
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                AppText.title(
                  text: context.localizations.totalPrice,
                  textSize: 13,
                  fontWeight: FontWeight.w600,
                ),
                Row(
                  children: [
                    AppText(
                      text: formatPrice(order.total),
                      textSize: 16,
                      fontWeight: FontWeight.w800,
                      color: context.colorScheme.primary,
                    ),
                    8.horizontalSpace,
                    AppText(
                      text: context.localizations.egp,
                      textSize: 12,
                      fontWeight: FontWeight.w600,
                      color: context.colorScheme.primary.withValues(alpha: 0.7),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(
    BuildContext context, {
    required String title,
    required String value,
    Color? valueColor,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        AppText.body(
          text: title,
          textSize: 11,
          color: context.colorScheme.shadow,
        ),
        AppText(
          text: value,
          textSize: 11,
          fontWeight: FontWeight.w600,
          color: valueColor ?? context.colorScheme.onSurface,
        ),
      ],
    );
  }
}

class _OrderDetailsSourceBanner extends StatelessWidget {
  final BaseState<String> state;

  const _OrderDetailsSourceBanner({required this.state});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OrderDetailsCubit>();
    final details = state.identifier == OrderDetailsCubit.detailsRequest;
    final failed = details && state.isFailure;
    final loading = details && state.isLoading;
    final message = state.error?.toString();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            cubit.refreshed
                ? context.localizations.orderDetailsLatest
                : context.localizations.orderDetailsSaved,
            key: ValueKey(
              cubit.refreshed ? 'order-details-latest' : 'order-details-saved',
            ),
          ),
          if (loading)
            SizedBox(
              key: const ValueKey('order-details-loading'),
              height: 2,
              width: double.infinity,
              child: ColoredBox(color: Theme.of(context).colorScheme.primary),
            ),
          if (failed) ...[
            const SizedBox(height: 6),
            Text(
              message == null || message.isEmpty
                  ? context.localizations.somethingWentWrong
                  : message,
            ),
            TextButton(
              key: const ValueKey('order-details-retry'),
              onPressed: () =>
                  cubit.load(id: cubit.order?.id?.toInt() ?? 0, force: true),
              child: Text(context.localizations.discoveryTryAgain),
            ),
          ],
        ],
      ),
    );
  }
}
