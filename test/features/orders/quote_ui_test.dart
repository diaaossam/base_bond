import 'package:bond/config/dependencies/injectable_dependencies.dart';
import 'package:bond/config/environment/environment_helper.dart';
import 'package:bond/core/enum/language.dart';
import 'package:bond/core/services/network/error/failures.dart';
import 'package:bond/core/utils/api_config.dart';
import 'package:bond/core/utils/app_strings.dart';
import 'package:bond/core/utils/app_size.dart';
import 'package:bond/features/orders/data/datasources/order_locale_data_source.dart';
import 'package:bond/features/orders/data/datasources/order_remote_data_source.dart';
import 'package:bond/features/orders/data/models/request/cart_params.dart';
import 'package:bond/features/orders/data/models/response/order_quote_model.dart';
import 'package:bond/features/orders/data/models/response/quote_hint_model.dart';
import 'package:bond/features/orders/data/repositories/order_repository_impl.dart';
import 'package:bond/features/orders/presentation/cubit/cart/cart_cubit.dart';
import 'package:bond/features/orders/presentation/cubit/quote/quote_cubit.dart';
import 'package:bond/features/orders/presentation/cubit/quote/quote_state_data.dart';
import 'package:bond/features/orders/presentation/widgets/cart/common/cart_body.dart';
import 'package:bond/features/orders/presentation/widgets/cart/common/cart_item_design.dart';
import 'package:bond/features/orders/presentation/widgets/cart/quote/promotion_hints.dart';
import 'package:bond/features/orders/presentation/widgets/cart/quote/quote_cart_scope.dart';
import 'package:bond/features/orders/presentation/widgets/cart/quote/quote_coupon_design.dart';
import 'package:bond/features/orders/presentation/widgets/cart/quote/quote_price_cart_design.dart';
import 'package:bond/features/promotions/data/models/response/bundle_model.dart';
import 'package:bond/generated/l10n.dart';
import 'package:bond/widgets/main_widget/custom_button.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/api_test_client.dart';
import 'quote_cubit_test.dart'
    show QuoteTestRepository, QuoteTestRemote, quoteProduct, quoteFixture;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late SharedPreferences prefs;
  late QuoteTestRemote remote;
  late QuoteTestRepository repository;
  late CartCubit cart;

  setUpAll(initializeApiTests);
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    await sl.reset();
    sl.registerSingleton<SharedPreferences>(prefs);
    remote = QuoteTestRemote();
    repository = QuoteTestRepository(
      OrderLocaleDataSourceImpl(sharedPreferences: prefs),
      remote,
    );
    cart = CartCubit(repository, prefs);
    ApiConfig.userToken = 'account-a';
    ApiConfig.isGuest = false;
    ApiConfig.language = Language.english;
  });
  tearDown(() async {
    await cart.close();
  });

  Future<void> pump(
    WidgetTester tester, {
    Widget? child,
    bool preview = true,
    String language = 'en',
  }) async {
    tester.view.physicalSize = const Size(360, 850);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SizeConfig.screenWidth = 360;
    SizeConfig.bodyHeight = 794;
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(360, 850),
        builder: (context, _) => BlocProvider.value(
          value: cart,
          child: MaterialApp(
            locale: Locale(language),
            supportedLocales: S.delegate.supportedLocales,
            localizationsDelegates: const [
              S.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: Scaffold(
              body: QuoteCartScope(
                enabled: preview,
                child: child ?? CartBody(quotePreviewEnabled: preview),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  }

  void uiTest(String name, Future<void> Function(WidgetTester) body) {
    testWidgets(name, (tester) async {
      try {
        await body(tester);
      } finally {
        await unmount(tester);
      }
    });
  }

  QuoteCubit currentQuote(WidgetTester tester) =>
      tester.element(find.byType(QuotePriceCartDesign)).read<QuoteCubit>();

  uiTest('preview is opt-in and disabled scope preserves product-only orders', (
    tester,
  ) async {
    expect(Environment.quotePreviewEnabled, isFalse);
    await tester.runAsync(() async {
      await cart.addToCart(quoteProduct());
      await cart.getCartData();
    });
    await pump(tester, preview: false, child: const Text('Legacy scope'));
    await tester.pump(const Duration(seconds: 2));
    expect(repository.requests, isEmpty);
    expect(cart.quotePreviewActive, isFalse);
    await tester.runAsync(
      () => cart.placeOrder(cart: CartParams(items: cart.cartList)),
    );
    expect(remote.orders, 1);
    await unmount(tester);
  });

  uiTest('preview lease blocks direct legacy order submission', (tester) async {
    await tester.runAsync(() async {
      await cart.addToCart(quoteProduct());
      await cart.getCartData();
    });
    final release = cart.beginQuotePreview();
    try {
      await tester.runAsync(
        () => cart.placeOrder(cart: CartParams(items: cart.cartList)),
      );
      expect(remote.orders, 0);
      expect(cart.state.isFailure, isTrue);
    } finally {
      release();
    }
  });

  for (final language in ['en', 'ar']) {
    uiTest(
      'preview uses backend amounts, protects checkout, and shows addressless shipping in $language',
      (tester) async {
        await tester.runAsync(() async {
          await cart.addToCart(quoteProduct());
          await cart.addBundle(BundleModel(id: 8, title: 'Bundle', price: 123));
          await cart.getCartData();
        });
        ApiConfig.language = language == 'ar'
            ? Language.arabic
            : Language.english;
        await pump(tester, language: language);
        await tester.pump(const Duration(milliseconds: 500));
        expect(repository.requests, hasLength(1));
        repository.responses.single.complete(
          Right(quoteFixture(total: 598.75)),
        );
        await tester.pump();
        expect(find.text('598.75 ${S.current.egp}'), findsOneWidget);
        expect(find.text('740 ${S.current.egp}'), findsOneWidget);
        expect(find.text('- 205 ${S.current.egp}'), findsOneWidget);
        expect(find.text('- 10 ${S.current.egp}'), findsOneWidget);
        expect(find.text(S.current.quoteAddressNeeded), findsOneWidget);
        expect(find.text(S.current.freeDeleivery), findsNothing);
        expect(find.text('999 ${S.current.egp}'), findsNothing);
        expect(cart.amount, 999);
        final pricing = currentQuote(tester);
        expect(pricing.isCurrent, isTrue);
        final button = find.byWidgetPredicate(
          (widget) =>
              widget is CustomButton && widget.text == S.current.placeOrder,
        );
        await tester.scrollUntilVisible(
          button,
          400,
          scrollable: find.byType(Scrollable).first,
        );
        expect(tester.widget<CustomButton>(button).isActive, isFalse);
        await unmount(tester);
        expect(tester.takeException(), isNull);
      },
    );
  }

  uiTest('coupon preview uses Quote messages and clears intent on removal', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await cart.addToCart(quoteProduct());
      await cart.getCartData();
    });
    await pump(tester);
    await tester.pump(const Duration(milliseconds: 500));
    repository.responses[0].complete(Right(quoteFixture()));
    await tester.pump();
    final couponField = find.descendant(
      of: find.byType(QuoteCouponDesign),
      matching: find.byType(TextField),
    );
    await tester.scrollUntilVisible(
      couponField,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(couponField, 'CODE');
    await tester.ensureVisible(find.text(S.current.apply));
    await tester.pumpAndSettle();
    await tester.tap(find.text(S.current.apply));
    await tester.pump(const Duration(seconds: 1));
    expect(repository.requests.last.couponCode, 'CODE');
    repository.responses[1].complete(Right(quoteFixture(couponValid: false)));
    await tester.pump();
    expect(find.text('Not compatible'), findsOneWidget);
    expect(find.text(S.current.discountApplied), findsNothing);
    expect(cart.couponDiscount, 0);
    await tester.tap(find.byTooltip(S.current.cancel));
    await tester.pump(const Duration(seconds: 1));
    expect(repository.requests.last.couponCode, isNull);
    expect(prefs.containsKey('coupon'), isFalse);
    repository.responses[2].complete(
      Right(
        OrderQuoteModel.fromJson(quoteFixture().toJson()..['coupon'] = null),
      ),
    );
    await tester.pump();
    expect(find.text('Not compatible'), findsNothing);
    await unmount(tester);
  });

  uiTest('refresh/failure retain interactions and visibly stale pricing', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await cart.addToCart(quoteProduct());
      await cart.getCartData();
    });
    await pump(tester);
    await tester.pump(const Duration(milliseconds: 500));
    repository.responses[0].complete(Right(quoteFixture(total: 240)));
    await tester.pump();
    final quote = currentQuote(tester);
    quote.setContext(addressId: 1);
    await tester.pump();
    expect(find.byType(CartItemDesign), findsOneWidget);
    expect(find.text(S.current.quoteStale), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    repository.responses[1].complete(
      const Left(ServerFailure(error: 'Offline', code: 0)),
    );
    await tester.pump();
    expect(find.text(S.current.quoteFailure), findsOneWidget);
    expect(find.text('240 ${S.current.egp}'), findsOneWidget);
    expect(quote.isCurrent, isFalse);
    await unmount(tester);
  });

  for (final language in ['en', 'ar']) {
    uiTest(
      'all documented promotion hints render without cart mutations in $language',
      (tester) async {
        final hints = [
          QuoteHintModel(
            promotionId: 1,
            promotionTitle: 'Backend title',
            type: 'add_buy_items',
            count: 1,
          ),
          QuoteHintModel(
            promotionId: 2,
            promotionTitle: 'عنوان العرض',
            type: 'add_get_items',
            count: 2,
          ),
          QuoteHintModel(promotionId: 3, type: 'spend_more', amount: 50.25),
          QuoteHintModel(promotionId: 4, type: 'limit_reached'),
          QuoteHintModel(promotionId: 5, type: 'unknown_future_hint'),
        ];
        await pump(
          tester,
          preview: false,
          language: language,
          child: PromotionHints(hints: hints),
        );
        expect(find.textContaining(S.current.quoteHintBuy), findsOneWidget);
        expect(find.textContaining(S.current.quoteHintReward), findsOneWidget);
        expect(find.textContaining('50.25 ${S.current.egp}'), findsOneWidget);
        expect(find.text(S.current.quoteHintLimit), findsOneWidget);
        expect(cart.isEmpty, isTrue);
        expect(repository.requests, isEmpty);
        expect(tester.takeException(), isNull);
        await unmount(tester);
      },
    );
  }

  uiTest(
    'scope clears pricing and refreshes safely on real ApiConfig notifications',
    (tester) async {
      await tester.runAsync(() async {
        await cart.addToCart(quoteProduct());
        await cart.getCartData();
      });
      await pump(tester);
      await tester.pump(const Duration(milliseconds: 500));
      repository.responses[0].complete(Right(quoteFixture()));
      await tester.pump();
      final quote = currentQuote(tester);
      ApiConfig.userToken = null;
      ApiConfig.isGuest = true;
      ApiConfig.changes.value++;
      await tester.pump();
      expect(quote.state.data!.quote, isNull);
      expect(quote.state.data!.phase, QuotePhase.guest);
      expect(find.text(S.current.quoteGuest), findsOneWidget);
      await tester.runAsync(() async {
        await prefs.setString(AppStrings.userToken, 'new-token');
      });
      ApiConfig.userToken = 'new-token';
      ApiConfig.isGuest = false;
      ApiConfig.changes.value++;
      await tester.runAsync(() => cart.getCartData());
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(repository.requests, hasLength(2));
      repository.responses[1].complete(Right(quoteFixture(total: 55)));
      await tester.pump();
      expect(quote.isCurrent, isTrue);
      await unmount(tester);
    },
  );

  uiTest('app pause invalidates pricing and resume refreshes it', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await cart.addToCart(quoteProduct());
      await cart.getCartData();
    });
    await pump(tester);
    await tester.pump(const Duration(milliseconds: 500));
    repository.responses[0].complete(Right(quoteFixture()));
    await tester.pump();
    final quote = currentQuote(tester);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    expect(quote.isCurrent, isFalse);
    await tester.pump(const Duration(seconds: 2));
    expect(repository.requests, hasLength(1));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump(const Duration(milliseconds: 500));
    expect(repository.requests, hasLength(2));
    await unmount(tester);
  });

  for (final broken in [true, false]) {
    uiTest(
      'real API pipeline handles ${broken ? 'malformed successful response' : 'network timeout'} locally',
      (tester) async {
        final client = ApiTestClient();
        final realRepository = (await tester.runAsync(
          () async => OrderRepositoryImpl(
            orderRemoteDataSource: OrderRemoteDataSourceImpl(
              dioConsumer: client.consumer,
            ),
            orderLocaleDataSource: OrderLocaleDataSourceImpl(
              sharedPreferences: prefs,
            ),
          ),
        ))!;
        final localCart = (await tester.runAsync(
          () async => CartCubit(realRepository, prefs),
        ))!;
        final quote = (await tester.runAsync(
          () async => QuoteCubit(realRepository),
        ))!;
        await tester.runAsync(() async {
          await localCart.addToCart(quoteProduct());
          await localCart.getCartData();
        });
        if (broken) {
          client.body = {
            'data': {'subtotal': 0},
          };
        } else {
          client.exceptionType = DioExceptionType.connectionTimeout;
        }
        quote.bind(localCart);
        await tester.pump(const Duration(milliseconds: 500));
        await tester.runAsync(() async {
          await Future<void>.delayed(Duration.zero);
        });
        await tester.pump();
        expect(quote.state.data!.phase, QuotePhase.failure);
        expect(quote.state.data!.quote, isNull);
        expect(localCart.cartList, hasLength(1));
        expect(remote.orders, 0);
        await tester.runAsync(() async {
          await quote.close();
          await localCart.close();
        });
        client.dispose();
      },
    );
  }
}
