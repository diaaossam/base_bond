import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:bond/config/dependencies/injectable_dependencies.dart';
import 'package:bond/config/router/app_router.gr.dart';
import 'package:bond/core/bloc/global_cubit/global_cubit.dart';
import 'package:bond/core/global_models/generic_model.dart';
import 'package:bond/core/services/language/language_sync.dart';
import 'package:bond/core/global_models/paginated_response.dart';
import 'package:bond/core/utils/app_size.dart';
import 'package:bond/features/main/data/models/category_model.dart';
import 'package:bond/features/main/presentation/cubit/category_details/category_details_cubit.dart';
import 'package:bond/features/main/presentation/pages/categories_details_screen.dart';
import 'package:bond/features/main/presentation/pages/categories_screen.dart';
import 'package:bond/features/main/presentation/widget/category_details/category_sidebar.dart';
import 'package:bond/features/product/data/datasources/product_remote_data_source.dart';
import 'package:bond/features/product/data/models/request/product_params.dart';
import 'package:bond/features/product/data/models/response/product_model.dart';
import 'package:bond/features/product/data/repositories/product_repository_impl.dart';
import 'package:bond/features/product/presentation/cubit/product_cubit.dart';
import 'package:bond/features/product/presentation/cubit/wishlist/wishlist_cubit.dart';
import 'package:bond/features/product/presentation/pages/all_products_screen.dart';
import 'package:bond/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<RootStackRouter> showBrowser(
    WidgetTester tester,
    _Catalog catalog, {
    Locale locale = const Locale('en'),
    CategoryModel? initialCategory,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repository = ProductRepositoryImpl(productRemoteDataSource: catalog);
    sl.pushNewScope(
      init: (scope) {
        scope.registerFactory(() => CategoryDetailsCubit(repository));
        scope.registerFactory(() => ProductCubit(repository));
        scope.registerFactory(() => WishlistCubit(repository));
      },
    );
    addTearDown(sl.popScope);

    final router = RootStackRouter.build(
      routes: [
        NamedRouteDef(
          name: 'CategoryEntry',
          path: '/',
          initial: true,
          builder: (_, _) => initialCategory == null
              ? const CategoriesScreen()
              : CategoriesDetailsScreen(category: initialCategory),
        ),
        AutoRoute(page: AllProductsRoute.page),
      ],
    );
    addTearDown(router.dispose);

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final global = GlobalCubit(prefs, LanguageSync.idle(prefs))
      ..locale = locale;
    addTearDown(global.close);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(360, 850),
        minTextAdapt: true,
        builder: (_, _) => MaterialApp.router(
          routerConfig: router.config(),
          locale: locale,
          supportedLocales: S.delegate.supportedLocales,
          localizationsDelegates: const [
            S.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          builder: (context, child) {
            SizeConfig().init(context);
            return BlocProvider.value(value: global, child: child!);
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    return router;
  }

  testWidgets('all hierarchy levels open the existing scoped product list', (
    tester,
  ) async {
    final catalog = _Catalog();
    final router = await showBrowser(tester, catalog);
    final shop = find.text('Shop All Products');

    Future<void> openProducts(
      Finder button,
      Map<String, Object> filters,
    ) async {
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(find.byType(AllProductsScreen), findsOneWidget);
      expect(catalog.productRequests.last.toJson(), {'page': 1, ...filters});
      router.pop();
      await tester.pumpAndSettle();
    }

    expect(find.text('0 products'), findsOneWidget);
    expect(find.text('3 products'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Serums')).dy,
      tester.getTopLeft(find.text('Toners')).dy,
    );
    expect(
      tester.getTopLeft(find.text('Serums')).dx,
      lessThan(tester.getTopLeft(find.text('Toners')).dx),
    );

    await openProducts(shop.first, {'category_id': 1});
    await openProducts(shop.at(1), {'category_id': 1, 'sub_category_id': 10});
    await openProducts(find.text('Serums'), {
      'category_id': 1,
      'sub_category_id': 10,
      'division_category_id': 100,
    });

    // This subcategory has no divisions.
    await openProducts(shop.at(2), {'category_id': 1, 'sub_category_id': 11});
    await tester.tap(find.text('Browse divisions'));
    await tester.pumpAndSettle();
    expect(find.text('Browse divisions'), findsOneWidget);
    expect(shop, findsNWidgets(3));

    final health = find.descendant(
      of: find.byType(CategorySidebar),
      matching: find.text('Health'),
    );
    await tester.tap(health);
    await tester.pumpAndSettle();
    expect(shop, findsOneWidget);
    await openProducts(shop, {'category_id': 2});

    await tester.tap(
      find.descendant(
        of: find.byType(CategorySidebar),
        matching: find.text('Care'),
      ),
    );
    await tester.pumpAndSettle();
    expect(catalog.subcategoryRequests, [1, 2]);
    expect(catalog.divisionRequests, [(1, 10), (1, 11)]);
    expect(catalog.catalogRequests, 1);
  });

  testWidgets(
    'deep link preselects its category and mirrors the layout in Arabic',
    (tester) async {
      final catalog = _Catalog();
      await showBrowser(
        tester,
        catalog,
        locale: const Locale('ar'),
        initialCategory: CategoryModel(id: 2),
      );
      final sidebar = find.byType(CategorySidebar);
      final shop = find.text('تسوّق كل المنتجات');
      expect(shop, findsOneWidget);
      expect(
        tester.getCenter(sidebar).dx,
        greaterThan(tester.getCenter(shop).dx),
      );
      expect(catalog.subcategoryRequests, [2]);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'division failure can be retried while shopping remains available',
    (tester) async {
      final catalog = _Catalog()..failDivisions = true;
      await showBrowser(tester, catalog);

      expect(find.text('Something went wrong'), findsOneWidget);
      expect(find.text('Shop All Products'), findsNWidgets(3));
      expect(find.text('Serums'), findsNothing);
      catalog.failDivisions = false;
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();

      expect(find.text('Something went wrong'), findsNothing);
      expect(find.text('Serums'), findsOneWidget);
      expect(catalog.divisionRequests, [(1, 10), (1, 10)]);
    },
  );

  test(
    'a late division response is cached without replacing a new selection',
    () async {
      final catalog = _Catalog()..divisionGate = Completer<void>();
      final repository = ProductRepositoryImpl(
        productRemoteDataSource: catalog,
      );
      final cubit = CategoryDetailsCubit(repository);
      addTearDown(cubit.close);

      await cubit.load();
      await Future<void>.delayed(Duration.zero);
      final categories = cubit.state.catalog.data!;
      cubit.selectCategory(categories.last);
      await Future<void>.delayed(Duration.zero);
      catalog.divisionGate!.complete();
      await Future<void>.delayed(Duration.zero);

      expect(cubit.state.category?.id, 2);
      expect(cubit.state.subcategories.data, isEmpty);
      expect(cubit.state.divisions.data, isNull);
      cubit.selectCategory(categories.first);
      expect(cubit.state.divisions.data?.first.id, 100);
      expect(catalog.subcategoryRequests, [1, 2]);
      expect(catalog.divisionRequests, [(1, 10)]);
    },
  );
}

class _Catalog implements ProductRemoteDataSource {
  int catalogRequests = 0;
  bool failDivisions = false;
  Completer<void>? divisionGate;
  final subcategoryRequests = <num>[];
  final divisionRequests = <(num, num)>[];
  final productRequests = <ProductParams>[];

  @override
  Future<List<CategoryModel>> getCategories() async {
    catalogRequests++;
    return [
      CategoryModel(id: 1, title: 'Care'),
      CategoryModel(id: 2, title: 'Health'),
    ];
  }

  @override
  Future<List<GenericModel>> getSubCategories({required num id}) async {
    subcategoryRequests.add(id);
    return id == 1
        ? const [
            GenericModel(id: 10, title: 'Face care'),
            GenericModel(id: 11, title: 'Body care'),
          ]
        : [];
  }

  @override
  Future<List<GenericModel>> getSubDivision({
    required num id,
    required num categoryId,
  }) async {
    divisionRequests.add((categoryId, id));
    if (failDivisions) throw StateError('Division endpoint unavailable');
    await divisionGate?.future;
    return id == 10
        ? [
            GenericModel.fromJson({
              'id': 100,
              'title': 'Serums',
              'products_count': 3,
            }),
            GenericModel.fromJson({
              'id': 101,
              'title': 'Toners',
              'products_count': '0',
            }),
            const GenericModel(id: 102, title: 'Cleansers'),
          ]
        : [];
  }

  @override
  Future<PaginatedResponse<ProductModel>> getProductPage(
    ProductParams params,
  ) async {
    productRequests.add(params);
    return const PaginatedResponse(data: [], pageNumber: 1, totalPages: 1);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
