import 'dart:async';

import 'package:bond/config/router/app_router.gr.dart';
import 'package:bond/core/bloc/helper/base_state.dart';
import 'package:bond/features/main/data/datasources/main_remote_data_source.dart';
import 'package:bond/features/main/data/models/banner_positions.dart';
import 'package:bond/features/main/data/models/banners_model.dart';
import 'package:bond/features/main/data/models/home_section_model.dart';
import 'package:bond/features/main/data/repositories/main_repository_impl.dart';
import 'package:bond/features/main/presentation/cubit/banner/banners_cubit.dart';
import 'package:bond/features/main/presentation/widget/home/banner/banner_navigation.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeMainRemoteDataSource implements MainRemoteDataSource {
  final List<Completer<List<BannersModel>>> pendingRequests = [];
  int bannerRequestCount = 0;

  @override
  Future<List<BannersModel>> getAllBanners({
    List<String>? types,
    String? position,
  }) {
    bannerRequestCount++;
    final completer = Completer<List<BannersModel>>();
    pendingRequests.add(completer);
    return completer.future;
  }

  @override
  Future<List<HomeSectionModel>> getHomeSections() async => const [];

  @override
  Future<HomeSectionItemsPage> getHomeSectionItems({
    required num id,
    required int page,
    int perPage = homeSectionItemsPerPage,
    String? itemType,
  }) {
    throw UnimplementedError();
  }
}

void main() {
  final fixedNow = DateTime(2026, 12, 15, 12, 0);

  group('BannersModel parsing & eligibility', () {
    test('handles string IDs, booleans, numeric display_order, and image fallback', () {
      final list = BannersModel.fromJsonList({
        'data': [
          {
            'id': '101',
            'title': '  Flash Sale  ',
            'type': ' BANNER ',
            'position': '  After  Slider  ',
            'display_order': '10',
            'is_active': '1',
            'status': 'Active',
            'image': 'https://cdn.example.com/primary.png',
            'image_url': 'https://cdn.example.com/fallback.png',
            'products': [
              {'id': '42'},
              {'id': 43},
            ],
          },
          {
            'id': 'promo-uuid-2',
            'type': 'interstitial',
            'position': '  APP   START ',
            'display_order': '2',
            'is_active': 1,
            'image': '   ',
            'image_url': 'https://cdn.example.com/interstitial.png',
          },
          {
            'id': 3,
            'type': 'banner',
            'is_active': 0,
            'image': 'https://cdn.example.com/inactive.png',
          },
          'malformed-entry',
          null,
        ],
      });

      expect(list, hasLength(3));
      expect(list[0].id, 101);
      expect(list[0].rawId, '101');
      expect(list[0].title, 'Flash Sale');
      expect(list[0].isBanner, isTrue);
      expect(list[0].normalizedPosition, 'after_slider');
      expect(list[0].parsedBannerPosition, BannerPosition.afterSlider);
      expect(list[0].displayOrder, 10);
      expect(list[0].isActive, isTrue);
      expect(list[0].resolvedImageUrl, 'https://cdn.example.com/primary.png');
      expect(list[0].ids, [42, 43]);

      expect(list[1].id, isNull);
      expect(list[1].rawId, 'promo-uuid-2');
      expect(list[1].isInterstitial, isTrue);
      expect(
        list[1].resolvedInterstitialPosition,
        InterstitialPosition.appStart,
      );
      expect(list[1].displayOrder, 2);
      expect(list[1].isActive, isTrue);
      expect(
        list[1].resolvedImageUrl,
        'https://cdn.example.com/interstitial.png',
      );

      expect(list[2].isActive, isFalse);
      expect(list[2].isEligibleAt(fixedNow), isFalse);
    });

    test('filters inactive, expired, and upcoming banners safely', () {
      final active = BannersModel.fromJson({
        'id': 1,
        'type': 'banner',
        'is_active': true,
        'status': 'active',
        'start_date': '2026-12-01',
        'end_date': '2026-12-15',
        'image': 'https://cdn.example.com/1.png',
      });
      final inactiveFlag = BannersModel.fromJson({
        'id': 2,
        'type': 'banner',
        'is_active': false,
        'image': 'https://cdn.example.com/2.png',
      });
      final inactiveStatus = BannersModel.fromJson({
        'id': 3,
        'type': 'banner',
        'status': 'draft',
        'image': 'https://cdn.example.com/3.png',
      });
      final expired = BannersModel.fromJson({
        'id': 4,
        'type': 'banner',
        'end_date': '2026-12-14',
        'image': 'https://cdn.example.com/4.png',
      });
      final upcoming = BannersModel.fromJson({
        'id': 5,
        'type': 'banner',
        'start_date': '2026-12-16T00:00:00',
        'image': 'https://cdn.example.com/5.png',
      });
      final malformedDates = BannersModel.fromJson({
        'id': 6,
        'type': 'banner',
        'start_date': 'not-a-date',
        'end_date': 'also-bad',
        'image': 'https://cdn.example.com/6.png',
      });

      expect(active.isEligibleAt(fixedNow), isTrue);
      expect(inactiveFlag.isEligibleAt(fixedNow), isFalse);
      expect(inactiveStatus.isEligibleAt(fixedNow), isFalse);
      expect(expired.isEligibleAt(fixedNow), isFalse);
      expect(upcoming.isEligibleAt(fixedNow), isFalse);
      expect(malformedDates.isEligibleAt(fixedNow), isTrue);
    });

    test('rejects invalid image URLs and falls back to valid image_url', () {
      final invalidBoth = BannersModel(
        id: 1,
        type: 'banner',
        image: 'javascript:alert(1)',
        imageUrl: 'not a valid url',
      );
      final fallback = BannersModel(
        id: 2,
        type: 'banner',
        image: 'relative/path.png',
        imageUrl: 'https://cdn.example.com/valid.png',
      );

      expect(invalidBoth.resolvedImageUrl, isNull);
      expect(fallback.resolvedImageUrl, 'https://cdn.example.com/valid.png');
    });
  });

  group('BannerCatalog categorization, grouping, fallback, and sorting', () {
    test('categorizes all four types together without cross-contamination', () {
      final catalog = BannerCatalog.fromBanners(
        [
          BannersModel.fromJson({
            'id': 1,
            'type': 'slider',
            'display_order': '2',
            'image': 'https://cdn.example.com/s1.png',
          }),
          BannersModel.fromJson({
            'id': 2,
            'type': 'popup',
            'display_order': '1',
            'title': 'Popup',
          }),
          BannersModel.fromJson({
            'id': 3,
            'type': 'banner',
            'position': 'home_top',
            'display_order': '1',
            'image': 'https://cdn.example.com/b1.png',
          }),
          BannersModel.fromJson({
            'id': 4,
            'type': 'interstitial',
            'position': 'app_start',
            'display_order': '1',
            'image': 'https://cdn.example.com/i1.png',
          }),
        ],
        now: fixedNow,
      );

      expect(catalog.sliders.map((b) => b.id), [1]);
      expect(catalog.popups.map((b) => b.id), [2]);
      expect(
        catalog.bannersFor(BannerPosition.homeTop).map((b) => b.id),
        [3],
      );
      expect(catalog.interstitials.map((b) => b.id), [4]);
    });

    test(
      'sorts numerically for string display_order and preserves API order on ties',
      () {
        final catalog = BannerCatalog.fromBanners(
          [
            BannersModel.fromJson({
              'id': 'a',
              'type': 'banner',
              'position': 'after_slider',
              'display_order': '10',
              'image': 'https://cdn.example.com/a.png',
            }),
            BannersModel.fromJson({
              'id': 'b',
              'type': 'banner',
              'position': 'after_slider',
              'display_order': '2',
              'image': 'https://cdn.example.com/b.png',
            }),
            BannersModel.fromJson({
              'id': 'c',
              'type': 'banner',
              'position': 'after_slider',
              'display_order': '2',
              'image': 'https://cdn.example.com/c.png',
            }),
            BannersModel.fromJson({
              'id': 'd',
              'type': 'banner',
              'position': 'after_slider',
              'display_order': '1',
              'image': 'https://cdn.example.com/d.png',
            }),
          ],
          now: fixedNow,
        );

        expect(
          catalog.bannersFor(BannerPosition.afterSlider).map((b) => b.rawId),
          ['d', 'b', 'c', 'a'],
        );
      },
    );

    test(
      'routes section banners to their slots when mounted, and routes missing, unknown, or unavailable section slots to home_bottom without duplicating',
      () {
        final rawBanners = [
          BannersModel.fromJson({
            'id': 1,
            'type': 'banner',
            'position': 'after_featured',
            'display_order': 3,
            'image': 'https://cdn.example.com/1.png',
          }),
          BannersModel.fromJson({
            'id': 2,
            'type': 'banner',
            'position': 'after_new_arrival',
            'display_order': 1,
            'image': 'https://cdn.example.com/2.png',
          }),
          BannersModel.fromJson({
            'id': 3,
            'type': 'banner',
            'position': 'after_best_seller',
            'display_order': 2,
            'image': 'https://cdn.example.com/3.png',
          }),
          BannersModel.fromJson({
            'id': 4,
            'type': 'banner',
            'position': null,
            'display_order': 4,
            'image': 'https://cdn.example.com/4.png',
          }),
          BannersModel.fromJson({
            'id': 5,
            'type': 'banner',
            'position': 'some_unknown_slot',
            'display_order': 5,
            'image': 'https://cdn.example.com/5.png',
          }),
          // Duplicate ID should never render twice.
          BannersModel.fromJson({
            'id': 5,
            'type': 'banner',
            'position': 'home_bottom',
            'display_order': 0,
            'image': 'https://cdn.example.com/5-dup.png',
          }),
          // Non-Home reusable positions stay in their own slots.
          BannersModel.fromJson({
            'id': 6,
            'type': 'banner',
            'position': 'products_top',
            'display_order': 1,
            'image': 'https://cdn.example.com/6.png',
          }),
          BannersModel.fromJson({
            'id': 7,
            'type': 'banner',
            'position': 'offers_top',
            'display_order': 1,
            'image': 'https://cdn.example.com/7.png',
          }),
        ];

        // When all Home slots are active (sections visible):
        final allActive = BannerCatalog.fromBanners(rawBanners, now: fixedNow);
        expect(
          allActive.bannersFor(BannerPosition.afterFeatured).map((b) => b.id),
          [1],
        );
        expect(
          allActive.bannersFor(BannerPosition.afterNewArrival).map((b) => b.id),
          [2],
        );
        expect(
          allActive.bannersFor(BannerPosition.afterBestSeller).map((b) => b.id),
          [3],
        );
        expect(
          allActive.bannersFor(BannerPosition.homeBottom).map((b) => b.id),
          [4, 5],
        );
        expect(
          allActive.bannersFor(BannerPosition.productsTop).map((b) => b.id),
          [6],
        );
        expect(
          allActive.bannersFor(BannerPosition.offersTop).map((b) => b.id),
          [7],
        );

        // When product sections are empty/unavailable, their banners fall back to home_bottom:
        final withoutProductSlots = Set<BannerPosition>.of(activeHomeBannerSlots)
          ..remove(BannerPosition.afterFeatured)
          ..remove(BannerPosition.afterNewArrival)
          ..remove(BannerPosition.afterBestSeller);
        final fallbackCatalog = BannerCatalog.fromBanners(
          rawBanners,
          now: fixedNow,
          mountedHomeSlots: withoutProductSlots,
        );
        expect(
          fallbackCatalog.bannersFor(BannerPosition.homeBottom).map((b) => b.id),
          [2, 3, 1, 4, 5],
        );
        expect(fallbackCatalog.bannersFor(BannerPosition.afterFeatured), isEmpty);
      },
    );

    test('interstitial position falls back to home_entry for empty or unknown', () {
      expect(
        InterstitialPosition.resolve('app_start'),
        InterstitialPosition.appStart,
      );
      expect(
        InterstitialPosition.resolve('  Home  Entry '),
        InterstitialPosition.homeEntry,
      );
      expect(InterstitialPosition.resolve(null), InterstitialPosition.homeEntry);
      expect(
        InterstitialPosition.resolve('checkout_complete'),
        InterstitialPosition.homeEntry,
      );
    });
  });

  group('BannerLink redirect_path support', () {
    test('resolves valid redirect_path when redirect_type is absent', () {
      final product = BannerLink.resolve(
        BannersModel.fromJson({'redirect_path': '/products/755'}),
      )!;
      expect(
        (product.route(productsTitle: 'Products', brandTitle: 'Brand')
                as ProductDetailsRoute)
            .args
            ?.product
            .id,
        755,
      );

      final category = BannerLink.resolve(
        BannersModel.fromJson({'redirect_path': 'categories/12'}),
      )!;
      expect(
        (category.route(productsTitle: 'Products', brandTitle: 'Brand')
                as CategoriesDetailsRoute)
            .args
            ?.category
            .id,
        12,
      );

      final offers = BannerLink.resolve(
        BannersModel.fromJson({'redirect_path': 'offers'}),
      )!;
      expect(
        offers.route(productsTitle: 'Products', brandTitle: 'Brand'),
        isA<AllOffersRoute>(),
      );

      expect(
        BannerLink.resolve(
          BannersModel.fromJson({'redirect_path': 'unknown/99'}),
        ),
        isNull,
      );
      expect(
        BannerLink.resolve(
          BannersModel.fromJson({'redirect_path': 'products/0'}),
        ),
        isNull,
      );
    });
  });

  group('BannersCubit request deduplication and stale response protection', () {
    test('deduplicates identical in-flight requests', () async {
      final remote = _FakeMainRemoteDataSource();
      final repo = MainRepositoryImpl(mainRemoteDataSource: remote);
      final cubit = BannersCubit(repo);
      addTearDown(cubit.close);

      // Constructor already started the first request.
      expect(remote.bannerRequestCount, 1);

      // Identical in-flight call reuses the same request.
      final secondCall = cubit.getBanners();
      expect(remote.bannerRequestCount, 1);

      remote.pendingRequests.first.complete([
        BannersModel(id: 1, type: 'slider'),
      ]);
      await secondCall;

      expect(cubit.state.status, BaseStatus.success);
      expect(cubit.state.data?.map((b) => b.id), [1]);
    });

    test('ignores stale responses when a newer forceRefresh completes first', () async {
      final remote = _FakeMainRemoteDataSource();
      final repo = MainRepositoryImpl(mainRemoteDataSource: remote);
      final cubit = BannersCubit(repo);
      addTearDown(cubit.close);

      final refreshFuture = cubit.getBanners(forceRefresh: true);
      expect(remote.bannerRequestCount, 2);

      // Newer response resolves first.
      remote.pendingRequests[1].complete([
        BannersModel(id: 20, type: 'banner'),
      ]);
      await refreshFuture;
      expect(cubit.state.data?.map((b) => b.id), [20]);

      // Stale older response resolves later and must be ignored.
      remote.pendingRequests[0].complete([
        BannersModel(id: 10, type: 'banner'),
      ]);
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.data?.map((b) => b.id), [20]);
    });
  });
}
