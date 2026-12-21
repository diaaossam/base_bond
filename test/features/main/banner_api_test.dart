import 'package:auto_route/auto_route.dart';
import 'package:bond/config/router/app_router.gr.dart';
import 'package:bond/features/main/data/models/banners_model.dart';
import 'package:bond/features/main/presentation/widget/home/banner/banner_navigation.dart';
import 'package:bond/features/main/presentation/widget/home/banner/home_banner_popup_dialog.dart';
import 'package:bond/features/main/presentation/widget/home/banner/popup_campaign_artwork.dart';
import 'package:bond/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses redirect fields and the supported banner types', () {
    final banners = BannersModel.fromJsonList({
      'data': [
        {
          'id': 1,
          'title': 'Winter offer',
          'redirect_type': ' Product ',
          'redirect_id': '755',
          'redirect_url': '  ',
          'redirect_path': 'products/755',
          'type': 'popup',
          'position': 'home',
          'display_order': 0,
          'products': [],
        },
        {'id': 2, 'type': 'slider'},
        {'id': 3, 'type': 'interstitial'},
      ],
    });

    expect(banners[0].redirectType, 'Product');
    expect(banners[0].redirectId, 755);
    expect(banners[0].redirectUrl, isNull);
    expect(banners[0].redirectPath, 'products/755');
    expect(banners[0].isPopup, isTrue);
    expect(banners[0].isOverlay, isTrue);
    expect(banners[1].isSlider, isTrue);
    expect(banners[1].isCarouselItem, isTrue);
    expect(banners[2].isInterstitial, isTrue);
    expect(banners.map((banner) => banner.id), [1, 2, 3]);
  });

  test('builds one type, repeated types, and an optional position', () {
    expect(const BannerParams().toJson(), isNull);
    expect(const BannerParams(types: ['popup']).toJson(), {'type': 'popup'});
    expect(
      const BannerParams(
        types: [' slider ', 'popup', 'slider', ''],
        position: ' home ',
      ).toJson(),
      {
        'type[]': ['slider', 'popup'],
        'position': 'home',
      },
    );
    expect(const BannerParams(position: '   ').toJson(), isNull);
  });

  test('resolves documented redirects and rejects invalid ones', () {
    BannerLink linkOf(Map<String, dynamic> json) {
      return BannerLink.resolve(BannersModel.fromJson(json))!;
    }

    final product = linkOf({'redirect_type': 'product', 'redirect_id': 755});
    expect(
      product.route(productsTitle: 'Products', brandTitle: 'Brand'),
      isA<ProductDetailsRoute>(),
    );
    expect(
      (product.route(productsTitle: 'Products', brandTitle: 'Brand')
              as ProductDetailsRoute)
          .args
          ?.product
          .id,
      755,
    );

    final category = linkOf({'redirect_type': 'category', 'redirect_id': 4});
    expect(
      (category.route(productsTitle: 'Products', brandTitle: 'Brand')
              as CategoriesDetailsRoute)
          .args
          ?.category
          .id,
      4,
    );

    final brand = linkOf({
      'redirect_type': 'brand',
      'redirect_id': 8,
      'title': 'Test 1',
    });
    final brandRoute =
        brand.route(productsTitle: 'Products', brandTitle: 'Test 1')
            as AllProductsRoute;
    expect(brandRoute.args?.title, 'Test 1');
    expect(brandRoute.args?.initialParams.brandId, 8);

    expect(
      linkOf({
        'redirect_type': 'offers',
      }).route(productsTitle: 'Products', brandTitle: 'Brand'),
      isA<AllOffersRoute>(),
    );

    final products = linkOf({'redirect_type': 'product_list'});
    final productsRoute =
        products.route(productsTitle: 'Products', brandTitle: 'Brand')
            as AllProductsRoute;
    expect(productsRoute.args?.initialParams.page, 1);
    expect(productsRoute.args?.initialParams.ids, isNull);
    expect(productsRoute.args?.fromHome, isTrue);

    for (final redirect in [
      {'redirect_type': 'product_list'},
      {'redirect_path': '/products'},
      <String, dynamic>{},
    ]) {
      final custom = linkOf({
        ...redirect,
        'products': [{'id': 10}, {'id': 11}],
      });
      final route = custom.route(productsTitle: 'Products', brandTitle: 'Brand')
          as AllProductsRoute;
      expect(route.args?.initialParams.ids, [10, 11]);
    }

    final external = linkOf({
      'redirect_type': 'external',
      'redirect_url': ' https://example.com/offer ',
    });
    expect(external.kind, BannerRedirectKind.external);
    expect(external.uri, Uri.parse('https://example.com/offer'));
    expect(
      external.route(productsTitle: 'Products', brandTitle: 'Brand'),
      isNull,
    );

    expect(
      BannerLink.resolve(
        BannersModel.fromJson({'redirect_type': null, 'redirect_path': null}),
      ),
      isNull,
    );
    expect(
      BannerLink.resolve(
        BannersModel.fromJson({'redirect_type': 'product', 'redirect_id': 0}),
      ),
      isNull,
    );
    expect(
      BannerLink.resolve(
        BannersModel.fromJson({'redirect_type': 'product', 'redirect_id': 1.5}),
      ),
      isNull,
    );
    expect(
      BannerLink.resolve(
        BannersModel.fromJson({
          'redirect_type': 'external',
          'redirect_url': 'javascript:alert(1)',
        }),
      ),
      isNull,
    );
    expect(
      BannerLink.resolve(
        BannersModel.fromJson({
          'redirect_type': 'chat',
          'redirect_id': 3,
          'products': [
            {'id': 9},
          ],
        }),
      ),
      isNull,
    );
  });

  test('keeps legacy product ids when the banner has no redirect', () {
    final link = BannerLink.resolve(
      BannersModel.fromJson({
        'products': [
          {'id': 7},
          {'id': 12},
        ],
      }),
    )!;
    final route =
        link.route(productsTitle: 'Products', brandTitle: 'Brand')
            as AllProductsRoute;
    expect(route.args?.initialParams.ids, [7, 12]);
    expect(route.args?.initialParams.page, 1);
    expect(route.args?.fromHome, isTrue);
  });

  testWidgets('popup follows a product redirect', (tester) async {
    num? openedId;
    final router = RootStackRouter.build(
      routes: [
        NamedRouteDef(
          name: 'Harness',
          path: '/',
          initial: true,
          builder: (context, data) => Scaffold(
            body: TextButton(
              onPressed: () => HomeBannerPopupDialog.show(
                context: context,
                banner: BannersModel(
                  redirectType: 'product',
                  redirectId: 755,
                  title: 'Winter offer',
                ),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
        NamedRouteDef(
          name: ProductDetailsRoute.name,
          path: '/product',
          builder: (_, data) {
            openedId = data.argsAs<ProductDetailsRouteArgs>().product.id;
            return const Scaffold(body: Text('Destination'));
          },
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: router.config(),
        locale: const Locale('en'),
        supportedLocales: S.delegate.supportedLocales,
        localizationsDelegates: const [
          S.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Products'), findsNothing);
    await tester.tap(find.byType(PopupCampaignArtwork));
    await tester.pumpAndSettle();
    expect(openedId, 755);
    expect(find.text('Destination'), findsOneWidget);
  });
}
