import 'dart:async';

import 'package:bond/core/services/network/error/failures.dart';
import 'package:bond/features/product/data/datasources/product_remote_data_source.dart';
import 'package:bond/features/product/data/models/request/compare_products_params.dart';
import 'package:bond/features/product/data/models/response/product_comparison_model.dart';
import 'package:bond/features/product/data/models/response/product_model.dart';
import 'package:bond/features/product/data/repositories/product_repository_impl.dart';
import 'package:bond/features/product/presentation/cubit/compare/compare_selection_cubit.dart';
import 'package:bond/features/product/presentation/cubit/compare/product_comparison_cubit.dart';
import 'package:bond/config/router/app_router.gr.dart';
import 'package:bond/features/product/presentation/widgets/compare/compare_selection_bar.dart';
import 'package:bond/features/product/presentation/widgets/compare/compare_selection_placement.dart';
import 'package:bond/generated/l10n.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('selection rejects duplicates and a fifth product', () {
    final cubit = CompareSelectionCubit();
    expect(cubit.toggle(_product(1)), CompareToggleResult.added);
    expect(cubit.toggle(_product(1)), CompareToggleResult.removed);
    expect(cubit.toggle(_product(1)), CompareToggleResult.added);
    expect(cubit.toggle(_product(0)), CompareToggleResult.ignored);
    for (final id in [2, 3, 4]) {
      expect(cubit.toggle(_product(id)), CompareToggleResult.added);
    }
    expect(cubit.state.ids, [1, 2, 3, 4]);
    expect(cubit.toggle(_product(5)), CompareToggleResult.limit);
    expect(cubit.state.ids, [1, 2, 3, 4]);
    cubit.remove(2);
    expect(cubit.state.ids, [1, 3, 4]);
    cubit.clear();
    expect(cubit.state.products, isEmpty);
    expect(cubit.state.canCompare, isFalse);
  });

  test('serializes distinct ids[] and stops outside 2 to 4', () {
    expect(CompareProductsParams.normalize([2, 2, 1, 0, -3, 3, 4, 5]), [
      2,
      1,
      3,
      4,
    ]);
    expect(CompareProductsParams([755, 753]).toJson(), {
      'ids[]': [755, 753],
    });
    expect(
      Transformer.urlEncodeQueryMap(CompareProductsParams([755, 753]).toJson()),
      'ids%5B%5D=755&ids%5B%5D=753',
    );
    expect(() => CompareProductsParams([755]).toJson(), throwsArgumentError);
    expect(() => CompareProductsParams([1, 1]).toJson(), throwsArgumentError);
  });

  test('parses mixed row values in response order', () {
    final comparison = ProductComparison.fromJson({
      'data': {
        'products': [
          _productJson(id: 755, title: 'First'),
          _productJson(id: 753, title: 'Second'),
        ],
        'rows': [
          {
            'key': 'price',
            'label': 'Price',
            'values': [116, 92.8],
            'is_different': true,
          },
          {
            'key': 'offers',
            'label': 'Offers',
            'values': [
              ['20% off', 'Bundle', null, ''],
              '20% off',
            ],
            'is_different': true,
          },
          {
            'key': 'in_stock',
            'label': 'Availability',
            'values': [true],
            'is_different': false,
          },
          {
            'key': 'brand',
            'label': 'Brand',
            'values': [null, null, 'extra'],
            'is_different': false,
          },
          {
            'key': 'note',
            'label': ' ',
            'values': ['skip me'],
          },
          'unsupported',
        ],
      },
    });

    expect(comparison.products.map((item) => item.id), [755, 753]);
    expect(comparison.rows.map((row) => row.key), [
      'price',
      'offers',
      'in_stock',
      'brand',
    ]);
    expect(comparison.rows.first.values.map((cell) => cell.number), [
      116,
      92.8,
    ]);
    expect(comparison.rows[1].values.first.items, ['20% off', 'Bundle']);
    expect(comparison.rows[1].values.last.kind, ComparisonValueKind.text);
    expect(comparison.rows[2].values.last.kind, ComparisonValueKind.empty);
    expect(comparison.rows[3].values, [
      const ComparisonCell.empty(),
      const ComparisonCell.empty(),
    ]);
    expect(
      visibleComparisonRows(
        comparison.rows,
        differencesOnly: true,
      ).map((row) => row.key),
      ['price', 'offers'],
    );
    expect(formatComparisonNumber(92.8), '92.8');
    expect(formatComparisonNumber(20), '20');
    expect(
      () => ProductComparison.fromJson({
        'data': {
          'products': ['bad'],
        },
      }),
      throwsFormatException,
    );
    expect(ProductComparison.fromJson({'data': null}).products, isEmpty);
  });

  test('comparison requests ignore stale and duplicate calls', () async {
    final repository = _CompareRepository();
    final cubit = ProductComparisonCubit(repository);
    final first = cubit.load([755, 753]);
    final duplicate = cubit.load([755, 753]);
    expect(repository.calls, [
      [755, 753],
    ]);
    final second = cubit.load([755, 1]);
    expect(repository.calls, [
      [755, 753],
      [755, 1],
    ]);
    repository.complete(
      [755, 1],
      Right(
        ProductComparison(
          products: [_product(755), _product(1)],
          rows: const [],
        ),
      ),
    );
    repository.complete(
      [755, 753],
      Right(
        ProductComparison(
          products: [_product(755), _product(753)],
          rows: const [],
        ),
      ),
    );
    await Future.wait([first, duplicate, second]);
    expect(cubit.state.data?.products.map((item) => item.id), [755, 1]);

    final failed = ProductComparisonCubit(
      _CompareRepository(
        result: const Left(
          ServerFailure(
            error: 'Choose at least 2 products to compare.',
            code: 422,
          ),
        ),
      ),
    );
    await failed.load([4, 5]);
    expect(failed.state.isFailure, isTrue);
    expect(failed.state.error, 'Choose at least 2 products to compare.');
    await failed.load([4]);
    expect(failed.state.isSuccess, isTrue);
    expect(failed.state.data?.canDisplay, isFalse);
    await cubit.close();
    await failed.close();
  });

  test('comparison bar stays above navigation and clear of cart', () {
    expect(compareBarBottomGap(CartRoute.name), -1);
    expect(compareBarBottomGap(ProductComparisonRoute.name), -1);
    expect(compareBarBottomGap(HomeRoute.name), 84);
    expect(compareBarBottomGap(ProductDetailsRoute.name), 96);
    expect(compareBarBottomGap(AllProductsRoute.name), 12);
  });

  testWidgets('comparison bar enables compare at two products', (tester) async {
    final selection = CompareSelectionCubit()..toggle(_product(755));
    await tester.pumpWidget(_app(selection, const Locale('ar')));
    await tester.pumpAndSettle();

    expect(find.text('1 من 4'), findsOneWidget);
    expect(find.text('مسح الكل'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(find.byKey(const ValueKey('compare-open')))
          .onPressed,
      isNull,
    );
    expect(
      Directionality.of(
        tester.element(find.byKey(const ValueKey('compare-open'))),
      ),
      TextDirection.rtl,
    );

    selection.toggle(_product(753));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<FilledButton>(find.byKey(const ValueKey('compare-open')))
          .onPressed,
      isNotNull,
    );
    await tester.tap(find.byKey(const ValueKey('compare-clear')));
    await tester.pumpAndSettle();
    expect(selection.state.products, isEmpty);
    expect(find.byKey(const ValueKey('compare-open')), findsNothing);
  });

  testWidgets('difference filter hides matching rows', (tester) async {
    final rows = [
      ComparisonRow(
        key: 'price',
        label: 'Price',
        values: const [ComparisonCell.number(10), ComparisonCell.number(12)],
        isDifferent: true,
      ),
      const ComparisonRow(
        key: 'brand',
        label: 'Brand',
        values: [ComparisonCell.empty(), ComparisonCell.empty()],
        isDifferent: false,
      ),
    ];
    await tester.pumpWidget(
      _app(
        CompareSelectionCubit(),
        const Locale('en'),
        child: _DifferenceFilter(rows: rows),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Price'), findsOneWidget);
    expect(find.text('Brand'), findsOneWidget);
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(find.text('Price'), findsOneWidget);
    expect(find.text('Brand'), findsNothing);
    expect(find.text('10'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
  });
}

class _DifferenceFilter extends StatefulWidget {
  const _DifferenceFilter({required this.rows});

  final List<ComparisonRow> rows;

  @override
  State<_DifferenceFilter> createState() => _DifferenceFilterState();
}

class _DifferenceFilterState extends State<_DifferenceFilter> {
  bool differencesOnly = false;

  @override
  Widget build(BuildContext context) {
    final visible = visibleComparisonRows(
      widget.rows,
      differencesOnly: differencesOnly,
    );
    return Column(
      children: [
        Switch(
          value: differencesOnly,
          onChanged: (value) => setState(() => differencesOnly = value),
        ),
        for (final row in visible) ...[
          Text(row.label),
          for (final cell in row.values)
            if (cell.kind == ComparisonValueKind.number)
              Text(formatComparisonNumber(cell.number!)),
        ],
      ],
    );
  }
}

Widget _app(CompareSelectionCubit selection, Locale locale, {Widget? child}) {
  return ScreenUtilInit(
    designSize: const Size(390, 800),
    builder: (context, _) => MaterialApp(
      locale: locale,
      supportedLocales: S.delegate.supportedLocales,
      localizationsDelegates: const [
        S.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: BlocProvider.value(
        value: selection,
        child: Scaffold(body: child ?? CompareSelectionBar(onCompare: () {})),
      ),
    ),
  );
}

class _Source implements ProductRemoteDataSource {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _CompareRepository extends ProductRepositoryImpl {
  _CompareRepository({this.result}) : super(productRemoteDataSource: _Source());

  final Either<Failure, ProductComparison>? result;
  final calls = <List<num>>[];
  final _pending = <String, Completer<Either<Failure, ProductComparison>>>{};

  @override
  Future<Either<Failure, ProductComparison>> compareProducts(List<num> ids) {
    calls.add(List<num>.from(ids));
    if (result != null) return Future.value(result);
    final completer = Completer<Either<Failure, ProductComparison>>();
    _pending[ids.join(',')] = completer;
    return completer.future;
  }

  void complete(List<num> ids, Either<Failure, ProductComparison> value) {
    _pending[ids.join(',')]!.complete(value);
  }
}

ProductModel _product(int id) => ProductModel.fromJson(
  json: _productJson(id: id, title: 'Product $id'),
  isRemote: true,
);

Map<String, dynamic> _productJson({required int id, required String title}) {
  return {
    'id': id,
    'title': title,
    'brand': null,
    'total_views': 0,
    'total_reviews': 0,
    'current_stock': 4,
    'sale_price': 10,
    'discount_percentage': 0,
    'is_added_to_wishlist': false,
  };
}
