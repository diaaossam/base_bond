import 'dart:async';

import 'package:bond/core/services/network/error/failures.dart';
import 'package:bond/features/main/data/datasources/main_remote_data_source.dart';
import 'package:bond/features/main/data/models/home_section_model.dart';
import 'package:bond/features/main/data/repositories/main_repository_impl.dart';
import 'package:bond/features/main/presentation/cubit/home_sections/home_section_items_cubit.dart';
import 'package:bond/features/main/presentation/cubit/home_sections/home_sections_cubit.dart';
import 'package:bond/features/main/presentation/widget/home/home_section_block.dart';
import 'package:bond/features/product/data/models/response/brand_model.dart';
import 'package:bond/features/product/data/models/response/product_model.dart';
import 'package:bond/generated/l10n.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('keeps backend order and skips empty or unsupported sections', () {
    final sections = HomeSectionModel.fromJsonList({
      'data': [
        {
          'id': 5,
          'title': 'Shop by brand',
          'source': 'brands',
          'item_type': 'brand',
          'items': [
            {
              'id': 1,
              'title': 'Test 1',
              'image': 'https://example.com/brand.jpg',
              'is_featured': true,
              'display_order': 1,
              'status': 'active',
            },
          ],
        },
        {
          'id': 2,
          'title': 'Best Deals',
          'source': 'best_deals',
          'item_type': 'product',
          'items': [
            _productJson(id: 1375, title: 'BONAMOUR'),
            {'id': 'not-a-product'},
          ],
        },
        {
          'id': 3,
          'title': 'Save More',
          'source': 'bundles',
          'item_type': 'bundle',
          'items': [
            {'id': 5, 'title': 'Cold pack', 'price': 150, 'components': []},
          ],
        },
        {
          'id': 9,
          'title': 'Unknown',
          'item_type': 'promotion',
          'items': [
            {'id': 1},
          ],
        },
        {
          'id': 10,
          'title': 'Empty products',
          'item_type': 'product',
          'items': null,
        },
        'not-a-section',
      ],
    });

    expect(sections.map((section) => section.title), [
      'Shop by brand',
      'Best Deals',
      'Save More',
      'Unknown',
      'Empty products',
    ]);
    expect(HomeSectionModel.visible(sections).map((section) => section.id), [
      5,
      2,
      3,
    ]);
    expect(sections[1].products.single.brand, isNull);
    expect(sections[0].brands.single.image, 'https://example.com/brand.jpg');
    expect(sections[0].brands.single.isFeatured, isTrue);
    expect(sections[2].bundles.single.title, 'Cold pack');
    expect(HomeSectionModel.fromJsonList({'data': null}), isEmpty);
  });

  test(
    'parses section items with a zero-based page and a one-based request',
    () {
      final page = HomeSectionItemsPage.fromJson({
        'pageNumber': 0,
        'totalPages': 2,
        'totalDataCount': 2,
        'meta': {
          'section': {
            'id': 4,
            'title': 'Cold & flu picks',
            'source': 'manual',
            'item_type': 'product',
          },
        },
        'data': [_productJson(id: 755, title: 'PANADOL EXTRA'), 'skip-me'],
      });

      expect(page.pageNumber, 0);
      expect(page.section.id, 4);
      expect(page.section.products.single.id, 755);
      expect(const HomeSectionItemsParams(page: 1).toJson(), {
        'page': 1,
        'perPage': 20,
      });
      expect(nextHomeSectionRequestPage(pageNumber: 0, totalPages: 2), 2);
      expect(nextHomeSectionRequestPage(pageNumber: 1, totalPages: 2), isNull);
      expect(
        () => const HomeSectionItemsParams(page: 0).toJson(),
        throwsArgumentError,
      );
    },
  );

  test('home sections load once and surface failures', () async {
    final repository = _HomeRepository();
    final cubit = HomeSectionsCubit(repository);
    final first = cubit.load();
    final second = cubit.load();
    expect(repository.sectionCalls, 1);
    repository.sections.complete(
      Right([
        const HomeSectionModel(
          id: 2,
          title: 'Best Deals',
          itemType: homeSectionProductType,
        ),
      ]),
    );
    await Future.wait([first, second]);
    expect(cubit.state.data?.single.title, 'Best Deals');

    final failed = _HomeRepository();
    final failedCubit = HomeSectionsCubit(failed);
    failed.sections.complete(
      const Left(ServerFailure(error: 'Offline', code: 0)),
    );
    await failedCubit.load();
    expect(failedCubit.state.isFailure, isTrue);
    await failedCubit.close();
    await cubit.close();
  });

  test('section items paginate, reject a bad page, and handle 404', () async {
    final repository = _HomeRepository(
      pages: [
        Right(
          HomeSectionItemsPage(
            section: HomeSectionModel(
              id: 4,
              title: 'Cold & flu picks',
              itemType: homeSectionProductType,
              products: [_product(755)],
            ),
            pageNumber: 0,
            totalPages: 3,
            totalDataCount: 3,
          ),
        ),
        Right(
          HomeSectionItemsPage(
            section: HomeSectionModel(
              itemType: homeSectionProductType,
              products: [_product(753)],
            ),
            pageNumber: 1,
            totalPages: 3,
          ),
        ),
        Right(
          HomeSectionItemsPage(
            section: HomeSectionModel(
              itemType: homeSectionProductType,
              products: [_product(1)],
            ),
            pageNumber: 9,
            totalPages: 3,
          ),
        ),
      ],
    );
    final cubit = HomeSectionItemsCubit(repository);
    await cubit.open(sectionId: 4, itemType: homeSectionProductType);
    expect(repository.requestedPages, [1]);
    expect(cubit.state.data?.section.products.map((item) => item.id), [755]);
    expect(cubit.state.data?.hasMore, isTrue);

    await cubit.loadMore();
    expect(repository.requestedPages, [1, 2]);
    expect(cubit.state.data?.section.products.map((item) => item.id), [
      755,
      753,
    ]);

    await cubit.loadMore();
    expect(repository.requestedPages, [1, 2, 3]);
    expect(cubit.state.data?.section.products.map((item) => item.id), [
      755,
      753,
    ]);
    expect(cubit.state.data?.hasMore, isFalse);

    final missing = _HomeRepository(
      pages: [const Left(ServerFailure(error: 'Missing', code: 404))],
    );
    final missingCubit = HomeSectionItemsCubit(missing);
    await missingCubit.open(sectionId: 99, itemType: homeSectionProductType);
    expect(missingCubit.state.isFailure, isTrue);
    expect(missingCubit.state.data?.unavailable, isTrue);
    await missingCubit.close();
    await cubit.close();
  });

  testWidgets('visible home sections keep the backend title order', (
    tester,
  ) async {
    final visible = HomeSectionModel.visible([
      HomeSectionModel(
        id: 8,
        title: 'More brands',
        itemType: homeSectionBrandType,
        brands: const [BrandModel(id: 2, title: 'Second')],
      ),
      HomeSectionModel(
        id: 5,
        title: 'Shop by brand',
        itemType: homeSectionBrandType,
        brands: const [BrandModel(id: 1, title: 'Test 1')],
      ),
      const HomeSectionModel(id: 9, title: 'Ignored', itemType: 'promotion'),
    ]);
    tester.view.physicalSize = const Size(390, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 800),
        builder: (context, child) => MaterialApp(
          locale: const Locale('ar'),
          supportedLocales: S.delegate.supportedLocales,
          localizationsDelegates: const [
            S.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: Scaffold(
            body: ListView(
              children: [
                for (final section in visible)
                  HomeSectionBlock(section: section),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('More brands'), findsOneWidget);
    expect(find.text('Shop by brand'), findsOneWidget);
    expect(find.text('Ignored'), findsNothing);
    expect(find.text('عرض الكل'), findsNWidgets(2));
    expect(
      tester.getTopLeft(find.text('More brands')).dy,
      lessThan(tester.getTopLeft(find.text('Shop by brand')).dy),
    );
    expect(
      Directionality.of(tester.element(find.text('More brands'))),
      TextDirection.rtl,
    );
  });
}

class _Source implements MainRemoteDataSource {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _HomeRepository extends MainRepositoryImpl {
  _HomeRepository({this.pages = const []})
    : super(mainRemoteDataSource: _Source());

  final sections = Completer<Either<Failure, List<HomeSectionModel>>>();
  final List<Either<Failure, HomeSectionItemsPage>> pages;
  final requestedPages = <int>[];
  int sectionCalls = 0;
  int _pageCalls = 0;

  @override
  Future<Either<Failure, List<HomeSectionModel>>> getHomeSections() {
    sectionCalls++;
    return sections.future;
  }

  @override
  Future<Either<Failure, HomeSectionItemsPage>> getHomeSectionItems({
    required num id,
    required int page,
    int perPage = homeSectionItemsPerPage,
    String? itemType,
  }) async {
    requestedPages.add(page);
    return pages[_pageCalls++];
  }
}

Map<String, dynamic> _productJson({required int id, required String title}) {
  return {
    'id': id,
    'title': title,
    'brand': null,
    'total_views': 0,
    'total_reviews': 0,
    'current_stock': 1,
    'sale_price': 10,
    'discount_percentage': 0,
  };
}

ProductModel _product(int id) => ProductModel.fromJson(
  json: _productJson(id: id, title: 'Product $id'),
  isRemote: true,
);
