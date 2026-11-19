import 'package:bond/config/environment/environment_helper.dart';
import 'package:bond/core/enum/language.dart';
import 'package:bond/core/enum/payment_type.dart';
import 'package:bond/core/services/network/error/failures.dart';
import 'package:bond/core/utils/api_config.dart';
import 'package:bond/core/utils/app_size.dart';
import 'package:bond/features/orders/data/datasources/order_locale_data_source.dart';
import 'package:bond/features/orders/presentation/cubit/cart/cart_cubit.dart';
import 'package:bond/features/orders/presentation/cubit/quote/quote_cubit.dart';
import 'package:bond/features/orders/presentation/widgets/cart/quote/quote_cart_scope.dart';
import 'package:bond/features/orders/presentation/widgets/cart/quote/preview_checkout_section.dart';
import 'package:bond/generated/l10n.dart';
import 'package:bond/widgets/main_widget/custom_button.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'promotion_checkout_test.dart' show CheckoutTestRepository, createdOrder;
import 'quote_cubit_test.dart' show QuoteTestRemote, quoteProduct, quoteFixture;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late SharedPreferences prefs;
  late CartCubit cart;
  late CheckoutTestRepository repository;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    ApiConfig.userToken = 'test';
    ApiConfig.isGuest = false;
    ApiConfig.language = Language.english;
    repository = CheckoutTestRepository(
      OrderLocaleDataSourceImpl(sharedPreferences: prefs),
      QuoteTestRemote(),
    );
    cart = CartCubit(repository, prefs);
  });
  tearDown(() async => cart.close());
  Future<void> drain(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.pump();
      await tester.runAsync(() async {
        await Future<void>.delayed(Duration.zero);
      });
    }
  }

  for (final (language, payment) in [
    ('en', PaymentType.cash),
    ('ar', PaymentType.cash),
    ('en', PaymentType.visa),
  ]) {
    testWidgets(
      'preview checkout renders, reconfirms and submits exactly once in $language ${payment.name}',
      (tester) async {
        tester.view.physicalSize = const Size(360, 850);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        SizeConfig.screenWidth = 360;
        SizeConfig.bodyHeight = 794;
        await tester.runAsync(() async {
          await cart.addToCart(quoteProduct());
          await cart.getCartData();
        });
        try {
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
                      enabled: true,
                      child: CustomScrollView(
                        slivers: [
                          PreviewCheckoutSection(
                            addressId: 1,
                            payment: payment,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
          final quote = tester
              .element(find.byType(PreviewCheckoutSection))
              .read<QuoteCubit>();
          quote.setContext(addressId: 1);
          await tester.pump(const Duration(milliseconds: 500));
          repository.responses.single.complete(Right(quoteFixture()));
          await tester.pump();
          await tester.pump();
          if (payment == PaymentType.visa) {
            expect(
              tester.widget<CustomButton>(find.byType(CustomButton)).isActive,
              isFalse,
            );
            expect(find.text(S.current.checkoutCardBlocked), findsOneWidget);
            expect(repository.orders, isEmpty);
            return;
          }
          expect(
            tester.widget<CustomButton>(find.byType(CustomButton)).isActive,
            isTrue,
          );
          await tester.tap(find.text(S.current.placeOrder));
          await tester.pump();
          expect(repository.orders, hasLength(1));
          repository.orderResults.single.complete(
            const Left(
              ServerFailure(
                error: 'Changed backend price',
                code: 400,
                domainCode: 'pricing_changed',
              ),
            ),
          );
          await drain(tester);
          expect(find.text(S.current.checkoutReviewPrices), findsOneWidget);
          await tester.pump(const Duration(seconds: 1));
          repository.responses.last.complete(
            Right(quoteFixture(total: 700.25)),
          );
          await tester.pump();
          await tester.pump();
          expect(repository.orders, hasLength(1));
          await tester.tap(find.text(S.current.checkoutConfirmPrices));
          await tester.pump();
          await tester.pump();
          await tester.tap(find.text(S.current.placeOrder));
          await tester.pump();
          expect(repository.orders, hasLength(2));
          repository.orderResults.last.complete(Right(createdOrder(total: 0)));
          await drain(tester);
          expect(find.text(S.current.orderPlacedSuccess), findsOneWidget);
          expect(find.text('#ORD-13'), findsOneWidget);
          expect(cart.isEmpty, isTrue);
          expect(tester.takeException(), isNull);
        } finally {
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump();
        }
      },
    );
  }
  test('default preview/release gate remains disabled', () {
    expect(Environment.quotePreviewEnabled, isFalse);
  });
}
