import 'package:auto_route/auto_route.dart';
import 'package:bond/config/router/app_router.gr.dart';
import 'package:bond/config/theme/app_theme.dart';
import 'package:bond/core/bloc/helper/base_state.dart';
import 'package:bond/core/enum/language.dart';
import 'package:bond/core/utils/api_config.dart';
import 'package:bond/features/main/data/models/nav_enum.dart';
import 'package:bond/features/main/presentation/pages/main_layout.dart';
import 'package:bond/features/main/presentation/widget/main_tab_app_bar.dart';
import 'package:bond/features/orders/presentation/cubit/cart/cart_cubit.dart';
import 'package:bond/features/orders/presentation/cubit/cart/cart_state_data.dart';
import 'package:bond/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

class _TabsCartCubit extends Cubit<BaseState<CartStateData>>
    implements CartCubit {
  _TabsCartCubit() : super(BaseState.initial(data: const CartStateData()));

  @override
  Future<void> getCartData() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late ScrollController scrollController;
  AllProductsRouteArgs? searchArgs;

  Future<void> showHome(
    WidgetTester tester, {
    String locale = 'en',
    bool dark = false,
    Size size = const Size(390, 844),
    double textScale = 1,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    tester.view.padding = const FakeViewPadding(top: 32);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetPadding);

    scrollController = ScrollController();
    searchArgs = null;
    final router = RootStackRouter.build(
      routes: [
        NamedRouteDef(
          name: 'HomeHarness',
          path: '/',
          initial: true,
          builder: (_, _) => Scaffold(
            body: NestedScrollView(
              controller: scrollController,
              headerSliverBuilder: (_, _) => const [MainTabSliverAppBar()],
              body: const CustomScrollView(
                slivers: [SliverToBoxAdapter(child: SizedBox(height: 1200))],
              ),
            ),
          ),
        ),
        NamedRouteDef(
          name: AllProductsRoute.name,
          path: '/products',
          builder: (_, data) {
            searchArgs = data.argsAs<AllProductsRouteArgs>();
            return const Scaffold(body: Text('Search destination'));
          },
        ),
        NamedRouteDef(
          name: NotificationsRoute.name,
          path: '/notifications',
          builder: (_, _) =>
              const Scaffold(body: Text('Notifications destination')),
        ),
      ],
    );
    addTearDown(router.dispose);
    addTearDown(scrollController.dispose);

    final language = locale == 'ar' ? Language.arabic : Language.english;
    await tester.pumpWidget(
      MaterialApp.router(
        debugShowCheckedModeBanner: false,
        routerConfig: router.config(),
        locale: Locale(locale),
        supportedLocales: S.delegate.supportedLocales,
        localizationsDelegates: const [
          S.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: dark
            ? ThemeManger.blackTheme(language: language)
            : ThemeManger.appTheme(language: language),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder searchBar() =>
      find.widgetWithText(TextButton, S.current.searchHint.trim());
  Finder notifications() => find.byTooltip(S.current.notifications);

  testWidgets('home search bar opens the product search', (tester) async {
    await showHome(tester);
    expect(find.byType(TextField), findsNothing);
    expect(tester.getSize(searchBar()).width, greaterThan(200));

    await tester.tap(searchBar());
    await tester.pumpAndSettle();

    expect(find.text('Search destination'), findsOneWidget);
    expect(searchArgs!.title, S.current.products);
    expect(searchArgs!.initialParams.page, 1);
    expect(searchArgs!.fromHome, isTrue);
  });

  testWidgets(
    'RTL controls stay visible and tappable as the header collapses',
    (tester) async {
      ApiConfig.isGuest = false;
      addTearDown(() => ApiConfig.isGuest = null);
      await showHome(
        tester,
        locale: 'ar',
        dark: true,
        size: const Size(320, 600),
        textScale: 2,
      );

      final expandedSearch = tester.getRect(searchBar());
      expect(
        tester.getRect(notifications()).right,
        lessThan(expandedSearch.left),
      );

      scrollController.jumpTo(scrollController.position.maxScrollExtent);
      await tester.pumpAndSettle();

      final collapsedSearch = tester.getRect(searchBar());
      expect(collapsedSearch.top, lessThan(expandedSearch.top));
      expect(collapsedSearch.top, greaterThanOrEqualTo(32));
      expect(
        tester.getSize(notifications()).shortestSide,
        greaterThanOrEqualTo(48),
      );
      expect(tester.takeException(), isNull);

      await tester.tap(notifications());
      await tester.pumpAndSettle();
      expect(find.text('Notifications destination'), findsOneWidget);
    },
  );

  testWidgets('main layout shows one branded header on every tab', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    tester.view.padding = const FakeViewPadding(top: 32);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetPadding);
    ApiConfig.isGuest = false;
    addTearDown(() => ApiConfig.isGuest = null);
    final cart = _TabsCartCubit();
    addTearDown(cart.close);

    final router = RootStackRouter.build(
      routes: [
        NamedRouteDef(
          name: MainLayoutRoute.name,
          path: '/',
          initial: true,
          builder: (_, _) => const MainLayoutScreen(),
          children: [
            NamedRouteDef(
              name: HomeRoute.name,
              path: 'home',
              initial: true,
              builder: (_, _) => const Scaffold(
                body: CustomScrollView(slivers: [MainTabSliverAppBar()]),
              ),
            ),
            for (final routeName in [
              FavouriteProductsRoute.name,
              OrdersRoute.name,
              CartRoute.name,
              SettingsRoute.name,
            ])
              NamedRouteDef(
                name: routeName,
                path: routeName,
                builder: (_, _) => Center(child: Text('Body of $routeName')),
              ),
          ],
        ),
        NamedRouteDef(
          name: AllProductsRoute.name,
          path: '/products',
          builder: (_, _) => const Scaffold(body: Text('Search destination')),
        ),
        NamedRouteDef(
          name: NotificationsRoute.name,
          path: '/notifications',
          builder: (_, _) =>
              const Scaffold(body: Text('Notifications destination')),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, _) => BlocProvider<CartCubit>.value(
          value: cart,
          child: MaterialApp.router(
            routerConfig: router.config(),
            theme: ThemeManger.appTheme(language: Language.english),
            locale: const Locale('en'),
            supportedLocales: S.delegate.supportedLocales,
            localizationsDelegates: const [
              S.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(MainTabSliverAppBar), findsOneWidget);
    expect(find.byType(MainTabAppBar), findsNothing);
    expect(find.text('More'), findsOneWidget);
    expect(find.byIcon(Icons.menu_rounded), findsOneWidget);
    final homeSearch = tester.getRect(searchBar());

    for (final tab in UserNavItem.values.skip(1)) {
      await tester.tap(find.text(tab.title));
      await tester.pumpAndSettle();

      expect(find.byType(MainTabAppBar), findsOneWidget);
      expect(find.byType(MainTabSliverAppBar), findsNothing);
      final headerContext = tester.element(find.byType(MainTabAppBar));
      expect(headerContext.tabsRouter.activeIndex, tab.index);
      expect(tester.getRect(searchBar()), homeSearch);
      expect(notifications(), findsOneWidget);
    }

    await tester.tap(searchBar());
    await tester.pumpAndSettle();
    expect(find.text('Search destination'), findsOneWidget);
    await router.maybePop();
    await tester.pumpAndSettle();

    await tester.tap(notifications());
    await tester.pumpAndSettle();
    expect(find.text('Notifications destination'), findsOneWidget);
    await router.maybePop();
    await tester.pumpAndSettle();

    await tester.tap(find.text(UserNavItem.home.title));
    await tester.pumpAndSettle();
    expect(find.byType(MainTabSliverAppBar), findsOneWidget);
    expect(find.byType(MainTabAppBar), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
