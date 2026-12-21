import 'package:bond/features/main/presentation/cubit/home_product_sections/home_product_sections_cubit.dart';
import 'dart:async';

import 'package:bond/core/global_models/paginated_response.dart';
import 'package:bond/features/product/data/datasources/product_remote_data_source.dart';
import 'package:bond/features/product/data/models/request/product_params.dart';
import 'package:bond/features/product/data/models/response/product_model.dart';
import 'package:bond/features/product/data/repositories/product_repository_impl.dart';
import 'package:bond/features/product/presentation/cubit/product_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';

import '../../helpers/api_test_client.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'Dio serializes every supported filter on the configured Products URI',
    () async {
      await initializeApiTests();
      final client = ApiTestClient()
        ..body = {
          'data': [
            {'id': 12},
          ],
          'meta': {'current_page': 2, 'last_page': 4, 'total': 67},
        };
      addTearDown(client.dispose);
      final repository = ProductRepositoryImpl(
        productRemoteDataSource: ProductRemoteDataSourceImpl(
          dioConsumer: client.consumer,
        ),
      );
      final params = ProductParams(
        page: 2,
        perPage: 20,
        search: ' بانادول Panadol ',
        categoryId: 1,
        subCategoryId: 2,
        divisionId: 3,
        brandId: 4,
        activeSubstanceId: 5,
        priceFrom: 10,
        priceTo: 500,
        isFeatured: true,
        isNewArrival: true,
        isBestSeller: true,
        ids: [10, 11, 12],
        sortBy: ProductParams.bestDealsSort,
      );
      final result = await repository.getProductPage(params);
      final page = result.getOrElse(
        () => throw StateError('Product page failed'),
      );
      expect(page.data.single.id, 12);
      expect(page.pageNumber, 2);
      expect(page.totalPages, 4);
      expect(page.totalDataCount, 67);
      final uri = client.requests.single.uri;
      expect(uri.path, '/api/v1/products');
      expect(uri.queryParametersAll, {
        'search': ['بانادول Panadol'],
        'category_id': ['1'],
        'sub_category_id': ['2'],
        'division_category_id': ['3'],
        'brand_id': ['4'],
        'active_substance_id': ['5'],
        'price_from': ['10'],
        'price_to': ['500'],
        'is_featured': ['1'],
        'is_new_arrival': ['1'],
        'is_best_seller': ['1'],
        'ids[]': ['10', '11', '12'],
        'sort': ['best_deals'],
        'perPage': ['20'],
        'page': ['2'],
      });
    },
  );

  test(
    'captures Home, search, filters, sort, and pagination request examples',
    () async {
      await initializeApiTests();
      final client = ApiTestClient()..body = {'data': []};
      addTearDown(client.dispose);
      final repository = ProductRepositoryImpl(
        productRemoteDataSource: ProductRemoteDataSourceImpl(
          dioConsumer: client.consumer,
        ),
      );
      final home = HomeProductSectionsCubit(repository);
      addTearDown(home.close);
      await home.loadAll();

      await repository.getProductPage(ProductParams(search: ' panadol '));
      await repository.getProductPage(
        ProductParams(
          categoryId: 1,
          subCategoryId: 2,
          divisionId: 3,
          brandId: 4,
          activeSubstanceId: 5,
          priceFrom: 10,
          priceTo: 500,
        ),
      );
      await repository.getProductPage(
        ProductParams(sortBy: ProductParams.bestDealsSort),
      );
      await repository.getProductPage(
        ProductParams(
          page: 2,
          search: 'panadol',
          sortBy: ProductParams.bestDealsSort,
          brandId: 4,
          ids: [10, 11, 12],
          perPage: 20,
        ),
      );

      expect(client.requests.map((request) => request.uri.query), [
        'page=1&is_featured=1&perPage=6',
        'page=1&is_new_arrival=1&perPage=6',
        'page=1&is_best_seller=1&perPage=6',
        'page=1&search=panadol',
        'page=1&category_id=1&sub_category_id=2&division_category_id=3&brand_id=4&active_substance_id=5&price_from=10&price_to=500',
        'page=1&sort=best_deals',
        'page=2&search=panadol&sort=best_deals&brand_id=4&ids%5B%5D=10&ids%5B%5D=11&ids%5B%5D=12&perPage=20',
      ]);
    },
  );

  test(
    'favorite updates are published for cards sharing the repository',
    () async {
      await initializeApiTests();
      final client = ApiTestClient()..body = {'message': 'ok'};
      addTearDown(client.dispose);
      final repository = ProductRepositoryImpl(
        productRemoteDataSource: ProductRemoteDataSourceImpl(
          dioConsumer: client.consumer,
        ),
      );
      final changes = <bool?>[];
      repository.favoriteChanges.addListener(
        () => changes.add(repository.favoriteOverride(10)),
      );
      await repository.toggleWishList(10, liked: true);
      await repository.toggleWishList(10, liked: false);
      expect(changes, [true, false]);
      expect(repository.favoriteOverride(11), isNull);
    },
  );

  test('omits empty filters, snapshots IDs, and clears nullable values', () {
    expect(
      ProductParams(
        search: ' ',
        ids: [],
        sortBy: '',
        isFeatured: false,
        isNewArrival: false,
        isBestSeller: false,
      ).toJson(),
      {'page': 1},
    );
    final ids = <num>[10, 11];
    final params = ProductParams(
      ids: ids,
      brandId: 4,
      search: 'panadol',
      priceFrom: 0,
    );
    ids.clear();
    expect(params.ids, [10, 11]);
    expect(() => params.ids!.clear(), throwsUnsupportedError);
    expect(params.copyWith(), params);
    expect(
      params.copyWith(ids: null, brandId: null, priceFrom: null, search: null),
      ProductParams(),
    );
  });

  test(
    'validates pagination and price bounds and clears category descendants',
    () {
      expect(() => ProductParams(page: 0), throwsArgumentError);
      expect(() => ProductParams(perPage: 0), throwsArgumentError);
      expect(() => ProductParams(priceTo: -1), throwsArgumentError);
      expect(() => ProductParams(priceFrom: double.nan), throwsArgumentError);
      expect(
        () => ProductParams(priceFrom: 20, priceTo: 10),
        throwsArgumentError,
      );
      final query = ProductParams(
        categoryId: 1,
        subCategoryId: 2,
        divisionId: 3,
        brandId: 4,
      );
      expect(query.withCategory(5), ProductParams(categoryId: 5, brandId: 4));
      expect(
        query.withSubCategory(null),
        ProductParams(categoryId: 1, brandId: 4),
      );
    },
  );

  test(
    'paginates, retries the same page, deduplicates IDs and respects last page',
    () async {
      final source = _PageSource();
      final cubit = _catalog(source);
      addTearDown(cubit.close);
      final query = ProductParams(
        page: 4,
        brandId: 2,
        search: 'panadol',
        sortBy: ProductParams.bestDealsSort,
        perPage: 2,
        isBestSeller: true,
      );
      cubit.initialize(query);
      final first = cubit.loadNextPage();
      await cubit.loadNextPage();
      expect(source.requests, [query.copyWith(page: 1)]);
      source.complete(0, [1, 2], lastPage: 2);
      await first;

      final second = cubit.loadNextPage();
      source.responses[1].completeError(StateError('offline'));
      await second;
      expect(cubit.state.paging.error, isNotNull);
      expect(cubit.state.paging.items!.map((p) => p.id), [1, 2]);

      final retry = cubit.loadNextPage();
      expect(source.requests[1], query.copyWith(page: 2));
      expect(source.requests[2], source.requests[1]);
      source.complete(2, [2, 3, 3], lastPage: 2);
      await retry;
      expect(cubit.state.paging.items!.map((p) => p.id), [1, 2, 3]);
      expect(cubit.state.paging.hasNextPage, isFalse);
      await cubit.loadNextPage();
      expect(source.requests, hasLength(3));

      cubit.applyFilters(query.copyWith(priceTo: 50));
      expect(source.requests.last, query.copyWith(page: 1, priceTo: 50));
      expect(cubit.state.paging.items, isNull);
      source.complete(3, [9], lastPage: 1);
      await Future<void>.delayed(Duration.zero);
    },
  );

  testWidgets('debounces, clears search, and ignores superseded responses', (
    tester,
  ) async {
    final source = _PageSource();
    final cubit = _catalog(source);
    addTearDown(cubit.close);
    cubit.initialize(ProductParams(brandId: 4));
    cubit.search('Pan');
    await tester.pump(const Duration(milliseconds: 300));
    cubit.search(' Panadol ');
    await tester.pump(const Duration(milliseconds: 400));
    expect(source.requests, isEmpty);
    await tester.pump(const Duration(milliseconds: 200));
    expect(source.requests.single.search, 'Panadol');
    cubit.search('Panadol ');
    await tester.pump(const Duration(milliseconds: 600));
    expect(source.requests, hasLength(1));

    cubit.search('بانادول');
    source.complete(0, [1], lastPage: 1);
    await tester.pump();
    expect(cubit.state.paging.items, isNull);
    await tester.pump(const Duration(milliseconds: 600));
    expect(source.requests.last.search, 'بانادول');
    source.complete(1, [2], lastPage: 1);
    await tester.pump();
    expect(cubit.state.paging.items!.single.id, 2);

    cubit.search('');
    await tester.pump(const Duration(milliseconds: 600));
    expect(source.requests.last, ProductParams(brandId: 4));
    source.complete(2, [], lastPage: 1);
    await tester.pump();
  });
}

ProductCubit _catalog(_PageSource source) =>
    ProductCubit(ProductRepositoryImpl(productRemoteDataSource: source));

class _PageSource implements ProductRemoteDataSource {
  final requests = <ProductParams>[];
  final responses = <Completer<PaginatedResponse<ProductModel>>>[];

  @override
  Future<PaginatedResponse<ProductModel>> getProductPage(ProductParams params) {
    requests.add(params);
    final response = Completer<PaginatedResponse<ProductModel>>();
    responses.add(response);
    return response.future;
  }

  void complete(int index, List<num> ids, {required int lastPage}) {
    responses[index].complete(
      PaginatedResponse(
        data: [for (final id in ids) ProductModel(id: id)],
        pageNumber: requests[index].page,
        totalPages: lastPage,
      ),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
