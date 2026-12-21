import 'package:bond/widgets/main_widget/custom_text_form_field.dart';
import 'package:bond/config/dependencies/injectable_dependencies.dart';
import 'package:bond/core/global_models/generic_model.dart';
import 'package:bond/core/utils/app_size.dart';
import 'package:bond/features/main/data/models/category_model.dart';
import 'package:bond/features/product/data/datasources/product_remote_data_source.dart';
import 'package:bond/features/product/data/models/request/product_params.dart';
import 'package:bond/features/product/data/models/response/brand_model.dart';
import 'package:bond/features/product/data/repositories/product_repository_impl.dart';
import 'package:bond/features/product/presentation/cubit/active_substances/active_substances_cubit.dart';
import 'package:bond/features/product/presentation/cubit/brand/brand_cubit.dart';
import 'package:bond/features/product/presentation/cubit/category/category_cubit.dart';
import 'package:bond/features/product/presentation/widgets/product/filter/product_filter_bottom_sheet.dart';
import 'package:bond/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'filter Cancel preserves results and Reset preserves route scope',
    (tester) async {
      final options = _Options();
      final repository = ProductRepositoryImpl(
        productRemoteDataSource: options,
      );
      sl.pushNewScope(
        init: (scope) {
          scope.registerSingleton(repository);
          scope.registerFactory(() => CategoryCubit(repository));
          scope.registerFactory(() => BrandCubit(repository));
          scope.registerFactory(() => ActiveSubstancesCubit(repository));
        },
      );
      addTearDown(sl.popScope);

      final navigation = ProductParams(
        brandId: 4,
        isFeatured: true,
        ids: [10, 12],
      );
      final previous = navigation.copyWith(
        search: 'Panadol',
        categoryId: 1,
        subCategoryId: 3,
        divisionId: 5,
        priceFrom: 10,
        priceTo: 100,
        isBestSeller: true,
        sortBy: ProductParams.bestDealsSort,
      );
      ProductParams? applied;

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(800, 600),
          builder: (_, _) => MaterialApp(
            localizationsDelegates: const [
              S.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: Scaffold(
              body: Builder(
                builder: (context) {
                  SizeConfig().init(context);
                  return TextButton(
                    onPressed: () => ProductFilterBottomSheet.show(
                      context,
                      initialParams: applied ?? previous,
                      navigationParams: navigation,
                      onApplyFilter: (params) => applied = params,
                    ),
                    child: const Text('Open'),
                  );
                },
              ),
            ),
          ),
        ),
      );

      Future<void> open() async {
        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();
      }

      await open();
      expect(options.subcategoryParents, contains(1));
      await tester.tap(find.text('Category two'));
      await tester.pumpAndSettle();
      expect(options.subcategoryParents, contains(2));
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      expect(applied, isNull);

      await open();
      expect(find.text('Category one'), findsOneWidget);
      final from = find.byWidgetPredicate(
        (widget) =>
            widget is CustomTextFormField &&
            widget.hintText == S.current.minPrice,
      );
      final to = find.byWidgetPredicate(
        (widget) =>
            widget is CustomTextFormField &&
            widget.hintText == S.current.maxPrice,
      );
      await tester.ensureVisible(from);
      await tester.pumpAndSettle();
      await tester.enterText(from, '200');
      await tester.enterText(to, '100');
      await tester.tap(find.text(S.current.applyFilter));
      await tester.pumpAndSettle();
      expect(find.text(S.current.invalidProductPriceRange), findsOneWidget);
      expect(applied, isNull);

      await tester.tap(find.text(S.current.reset));
      await tester.pumpAndSettle();
      expect(applied, isNull);
      await tester.tap(find.text(S.current.applyFilter));
      await tester.pumpAndSettle();
      expect(applied, navigation.copyWith(search: 'Panadol'));
    },
  );
}

class _Options implements ProductRemoteDataSource {
  final subcategoryParents = <num>[];

  @override
  Future<List<CategoryModel>> getCategories() async => [
    CategoryModel(id: 1, title: 'Category one'),
    CategoryModel(id: 2, title: 'Category two'),
  ];

  @override
  Future<List<GenericModel>> getSubCategories({required num id}) async {
    subcategoryParents.add(id);
    return [GenericModel(id: id == 1 ? 3 : 6, title: 'Subcategory')];
  }

  @override
  Future<List<GenericModel>> getSubDivision({
    required num id,
    required num categoryId,
  }) async => [GenericModel(id: 5, title: 'Division')];

  @override
  Future<List<BrandModel>> getBrands({
    bool? featured,
    bool? hasProducts,
  }) async => [BrandModel(id: 4, title: 'Brand four')];

  @override
  Future<List<GenericModel>> getActiveSubstances() async => [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
