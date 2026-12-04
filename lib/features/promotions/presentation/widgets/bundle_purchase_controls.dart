import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../config/environment/environment_helper.dart';
import '../../../../core/bloc/helper/base_state.dart';
import '../../../../core/extensions/app_localizations_extension.dart';
import '../../../../widgets/main_widget/custom_button.dart';
import '../../../orders/data/models/request/bundle_cart_item.dart';
import '../../../orders/presentation/cubit/cart/cart_cubit.dart';
import '../../../orders/presentation/cubit/cart/cart_state_data.dart';
import '../../data/models/response/bundle_model.dart';

class BundlePurchaseControls extends StatefulWidget {
  final BundleModel bundle;
  final bool compact;
  const BundlePurchaseControls({
    super.key,
    required this.bundle,
    this.compact = false,
  });
  @override
  State<BundlePurchaseControls> createState() => _BundlePurchaseControlsState();
}

class _BundlePurchaseControlsState extends State<BundlePurchaseControls> {
  bool _busy = false;
  @override
  void initState() {
    super.initState();
    if (Environment.quotePreviewEnabled && !widget.compact) {
      context.read<CartCubit>().restoreBundles();
    }
  }

  Future<void> _change(bool increase) async {
    if (_busy || !Environment.quotePreviewEnabled) return;
    final id = widget.bundle.id;
    if (id == null || !id.isFinite || id < 1 || id != id.toInt()) return;
    setState(() => _busy = true);
    final cart = context.read<CartCubit>();
    final saved = increase
        ? await cart.addBundle(widget.bundle)
        : await cart.setBundleQuantity(
            promotionId: id.toInt(),
            isIncrease: false,
          );
    if (!mounted) return;
    setState(() => _busy = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          saved
              ? context.localizations.bundleSelectionUpdated
              : context.localizations.bundleSelectionFailed,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!Environment.quotePreviewEnabled) return const SizedBox.shrink();
    final id = widget.bundle.id;
    if (id == null || !id.isFinite || id < 1 || id != id.toInt()) {
      return const SizedBox.shrink();
    }
    return BlocBuilder<CartCubit, BaseState<CartStateData>>(
      builder: (context, state) {
        final cart = context.read<CartCubit>();
        final matches = cart.bundleCartList.where(
          (item) => item.promotionId == id,
        );
        final quantity = matches.isEmpty ? 0 : matches.single.quantity;
        final allowed = BundleCartItem(
          promotionId: id.toInt(),
          quantity: 1,
          snapshot: widget.bundle,
        ).allowsQuantity(quantity + 1);
        final button = CustomButton(
          text: context.localizations.bundleAddToCart,
          isActive: !_busy && allowed,
          isLoading: _busy,
          radius: 12,
          height: 52,
          press: () => _change(true),
        );
        if (widget.compact) {
          return ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: button,
          );
        }
        return Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  tooltip: context.localizations.bundleDecrease,
                  onPressed: !_busy && quantity > 0
                      ? () => _change(false)
                      : null,
                  icon: const Icon(Icons.remove),
                ),
                Text(
                  '${context.localizations.bundleInCart}: $quantity',
                  key: const ValueKey('bundle-detail-quantity'),
                ),
                IconButton(
                  tooltip: context.localizations.bundleIncrease,
                  onPressed: !_busy && allowed ? () => _change(true) : null,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            button,
            const SizedBox(height: 8),
            Text(
              context.localizations.discoveryQuoteNotice,
              textAlign: TextAlign.center,
            ),
          ],
        );
      },
    );
  }
}
