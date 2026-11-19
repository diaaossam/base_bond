import '../../../cubit/checkout/checkout_cubit.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../config/router/app_router.gr.dart';
import '../../../../../../core/utils/api_config.dart';
import '../../../cubit/cart/cart_cubit.dart';
import '../../../cubit/quote/quote_cubit.dart';

class QuoteCartScope extends StatefulWidget {
  final bool enabled;
  final Widget child;
  const QuoteCartScope({super.key, required this.enabled, required this.child});

  @override
  State<QuoteCartScope> createState() => _QuoteCartScopeState();
}

class _QuoteCartScopeState extends State<QuoteCartScope>
    with WidgetsBindingObserver {
  QuoteCubit? _quote;
  VoidCallback? _releasePreview;
  TabsRouter? _tabs;
  bool _resumed = true;
  (String?, bool?)? _session;

  @override
  void initState() {
    super.initState();
    if (widget.enabled) {
      final cart = context.read<CartCubit>();
      _releasePreview = cart.beginQuotePreview();
      _session = (ApiConfig.userToken, ApiConfig.isGuest);
      ApiConfig.changes.addListener(_configurationChanged);
      _quote = QuoteCubit(cart.orderRepository)..bind(cart);
      WidgetsBinding.instance.addObserver(this);
    }
  }

  void _configurationChanged() {
    final session = (ApiConfig.userToken, ApiConfig.isGuest);
    if (_session == session) return;
    final cart = context.read<CartCubit>();
    if (_session?.$1 != null && _session != session) cart.deleteCoupon();
    _session = session;
    cart.getCartData();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_quote == null) return;
    final tabs = TabsRouterScope.of(context)?.controller;
    if (_tabs != tabs) {
      _tabs?.removeListener(_visibilityChanged);
      _tabs = tabs;
      _tabs?.addListener(_visibilityChanged);
    }
    _visibilityChanged();
  }

  void _visibilityChanged() => _quote?.setActive(
    _resumed && (_tabs == null || _tabs!.current.name == CartRoute.name),
  );

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _resumed = state == AppLifecycleState.resumed;
    _visibilityChanged();
  }

  @override
  Widget build(BuildContext context) => _quote == null
      ? widget.child
      : MultiBlocProvider(
          providers: [
            BlocProvider.value(value: _quote!),
            BlocProvider<CheckoutCubit>.value(
              value: context.read<CartCubit>().checkout,
            ),
          ],
          child: widget.child,
        );

  @override
  void dispose() {
    _tabs?.removeListener(_visibilityChanged);
    ApiConfig.changes.removeListener(_configurationChanged);
    WidgetsBinding.instance.removeObserver(this);
    _quote?.close();
    _releasePreview?.call();
    super.dispose();
  }
}
