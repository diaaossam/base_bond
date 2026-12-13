import 'dart:async';

import 'package:bond/core/services/network/error/failures.dart';
import 'package:bond/features/orders/data/datasources/order_locale_data_source.dart';
import 'package:bond/features/orders/data/datasources/order_remote_data_source.dart';
import 'package:bond/features/orders/data/repositories/order_repository_impl.dart';
import 'package:bond/features/orders/presentation/cubit/cart/cart_cubit.dart';
import 'package:bond/features/product/data/datasources/product_remote_data_source.dart';
import 'package:bond/features/product/data/models/response/product_model.dart';
import 'package:bond/features/product/data/repositories/product_repository_impl.dart';
import 'package:bond/features/product/presentation/cubit/similar/similar_products_cubit.dart';
import 'package:bond/features/product/presentation/cubit/wishlist/wishlist_cubit.dart';
import 'package:bond/features/product/presentation/widgets/product/product_item_horizontal_widget.dart';
import 'package:bond/features/product/presentation/widgets/product_details/similar_products_section.dart';
import 'package:bond/generated/l10n.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'parses similar products in backend order and treats null data as empty',
    () {
      expect(similarProductsLimit, 10);
      final products = parseSimilarProducts({
        'data': [_json(id: 3, title: 'ABIMOL'), _json(id: 9, title: 'Second')],
      });
      expect(products.map((item) => item.title), ['ABIMOL', 'Second']);
      expect(products.first.brand?.title, 'Test 1');
      expect(parseSimilarProducts({'data': null}), isEmpty);
      expect(parseSimilarProducts({'data': []}), isEmpty);
    },
  );

  test(
    'similar requests stay independent, ordered, and free of stale data',
    () async {
      final repository = _SimilarRepository();
      final cubit = SimilarProductsCubit(repository);
      final first = cubit.load(1);
      final duplicate = cubit.load(1);
      expect(repository.ids, [1]);
      final second = cubit.load(2);
      expect(cubit.state.isLoading, isTrue);
      expect(cubit.state.data, isNull);
      repository.complete(
        2,
        Right([_product(9, 'Second'), _product(3, 'First')]),
      );
      repository.complete(1, Right([_product(3, 'Old')]));
      await Future.wait([first, duplicate, second]);
      expect(cubit.state.data?.map((item) => item.id), [9, 3]);

      final failed = SimilarProductsCubit(
        _SimilarRepository(
          immediate: const Left(ServerFailure(error: 'Unavailable', code: 500)),
        ),
      );
      await failed.load(4);
      expect(failed.state.isFailure, isTrue);
      expect(failed.state.error, 'Unavailable');
      await failed.load(0);
      expect(failed.state.isSuccess, isTrue);
      expect(failed.state.data, isEmpty);
      await cubit.close();
      await failed.close();
    },
  );

  testWidgets(
    'hides an empty section, retries failures, and follows the next product',
    (tester) async {
      tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final cart = CartCubit(
        OrderRepositoryImpl(
          orderRemoteDataSource: _Orders(),
          orderLocaleDataSource: OrderLocaleDataSourceImpl(
            sharedPreferences: prefs,
          ),
        ),
        prefs,
      );
      addTearDown(cart.close);
      final repository = _SimilarRepository();
      final cubit = SimilarProductsCubit(repository);
      addTearDown(cubit.close);
      final host = GlobalKey<_HostState>();

      await tester.pumpWidget(_app(cart, cubit, _Host(key: host)));
      await tester.pump();
      expect(
        find.byKey(const ValueKey('similar-products-shimmer')),
        findsOneWidget,
      );
      expect(find.text('Old'), findsNothing);

      repository.complete(1, const Right([]));
      await tester.pumpAndSettle();
      expect(find.text('منتجات مشابهة'), findsNothing);

      host.currentState!.change(8);
      await tester.pump();
      repository.complete(
        8,
        const Left(ServerFailure(error: 'Unavailable', code: 500)),
      );
      await tester.pumpAndSettle();
      expect(find.text('Unavailable'), findsOneWidget);
      expect(
        find.text('للتصفح فقط، ولا يعني عرضها أنه يمكن استبدال أحدها بالآخر.'),
        findsOneWidget,
      );
      expect(
        Directionality.of(tester.element(find.text('منتجات مشابهة'))),
        TextDirection.rtl,
      );

      await tester.tap(find.byKey(const ValueKey('similar-products-retry')));
      await tester.pump();
      repository.complete(
        8,
        Right([_product(3, 'ABIMOL'), _product(9, 'Second')]),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ProductItemHorizontalWidget), findsNWidgets(2));
      expect(find.text('ABIMOL'), findsOneWidget);
      expect(find.text('Second'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('ABIMOL')).dx,
        greaterThan(tester.getTopLeft(find.text('Second')).dx),
      );

      host.currentState!.change(5);
      await tester.pump();
      await tester.pump();
      expect(find.text('ABIMOL'), findsNothing);
      expect(
        find.byKey(const ValueKey('similar-products-shimmer')),
        findsOneWidget,
      );
      repository.complete(5, Right([_product(5, 'Next')]));
      await tester.pumpAndSettle();
      expect(find.text('Next'), findsOneWidget);
      expect(find.text('ABIMOL'), findsNothing);
      expect(repository.ids, [1, 8, 8, 5]);
    },
  );
}

class _Host extends StatefulWidget {
  const _Host({super.key});

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  num productId = 1;

  void change(num id) => setState(() => productId = id);

  @override
  Widget build(BuildContext context) {
    return SimilarProductsSection(productId: productId);
  }
}

Widget _app(CartCubit cart, SimilarProductsCubit similar, Widget child) {
  return ScreenUtilInit(
    designSize: const Size(390, 800),
    builder: (context, _) => MaterialApp(
      locale: const Locale('ar'),
      supportedLocales: S.delegate.supportedLocales,
      localizationsDelegates: const [
        S.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: MultiBlocProvider(
        providers: [
          BlocProvider.value(value: cart),
          BlocProvider.value(value: similar),
          BlocProvider(
            create: (_) => WishlistCubit(
              ProductRepositoryImpl(productRemoteDataSource: _Products()),
            ),
          ),
        ],
        child: Scaffold(body: child),
      ),
    ),
  );
}

class _Products implements ProductRemoteDataSource {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Orders implements OrderRemoteDataSource {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _SimilarRepository extends ProductRepositoryImpl {
  _SimilarRepository({this.immediate})
    : super(productRemoteDataSource: _Products());

  final Either<Failure, List<ProductModel>>? immediate;
  final ids = <num>[];
  final _pending = <num, Completer<Either<Failure, List<ProductModel>>>>{};

  @override
  Future<Either<Failure, List<ProductModel>>> getSimilarProducts(num id) {
    ids.add(id);
    if (immediate != null) return Future.value(immediate);
    final completer = Completer<Either<Failure, List<ProductModel>>>();
    _pending[id] = completer;
    return completer.future;
  }

  void complete(num id, Either<Failure, List<ProductModel>> value) {
    _pending[id]!.complete(value);
  }
}

ProductModel _product(int id, String title) => ProductModel.fromJson(
  json: _json(id: id, title: title),
  isRemote: true,
);

Map<String, dynamic> _json({required int id, required String title}) {
  return {
    'id': id,
    'title': title,
    'brand': {'id': 1, 'title': 'Test 1', 'image': null},
    'total_views': 0,
    'total_reviews': 0,
    'current_stock': 4,
    'sale_price': 24,
    'discount_percentage': 0,
    'promotions': [],
  };
}
