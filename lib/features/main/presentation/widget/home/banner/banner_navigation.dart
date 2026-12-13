import 'package:auto_route/auto_route.dart';
import 'package:bond/config/router/app_router.gr.dart';
import 'package:bond/core/extensions/app_localizations_extension.dart';
import 'package:bond/features/main/data/models/banners_model.dart';
import 'package:bond/features/main/data/models/category_model.dart';
import 'package:bond/features/product/data/models/request/product_params.dart';
import 'package:bond/features/product/data/models/response/product_model.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

enum BannerRedirectKind {
  product,
  category,
  brand,
  offers,
  productList,
  external,
}

class BannerLink {
  const BannerLink._({
    required this.kind,
    this.id,
    this.ids,
    this.uri,
    this.fromHome = false,
  });

  final BannerRedirectKind kind;
  final int? id;
  final List<num>? ids;
  final Uri? uri;
  final bool fromHome;

  bool get opensProductList => kind == BannerRedirectKind.productList;

  static BannerLink? resolve(BannersModel banner) {
    final type = banner.redirectType?.trim().toLowerCase();
    if (type == null || type.isEmpty) {
      if (banner.ids == null || banner.ids!.isEmpty) return null;
      return BannerLink._(
        kind: BannerRedirectKind.productList,
        ids: banner.ids,
        fromHome: true,
      );
    }

    switch (type) {
      case 'product':
      case 'category':
      case 'brand':
        final id = _positiveId(banner.redirectId);
        if (id == null) return null;
        return BannerLink._(kind: _kindFor(type), id: id);
      case 'offers':
        return const BannerLink._(kind: BannerRedirectKind.offers);
      case 'product_list':
        return const BannerLink._(
          kind: BannerRedirectKind.productList,
          fromHome: true,
        );
      case 'external':
        final uri = _externalUri(banner.redirectUrl);
        if (uri == null) return null;
        return BannerLink._(kind: BannerRedirectKind.external, uri: uri);
      default:
        return null;
    }
  }

  PageRouteInfo? route({
    required String productsTitle,
    required String brandTitle,
  }) {
    switch (kind) {
      case BannerRedirectKind.product:
        return ProductDetailsRoute(product: ProductModel(id: id));
      case BannerRedirectKind.category:
        return CategoriesDetailsRoute(category: CategoryModel(id: id));
      case BannerRedirectKind.brand:
        return AllProductsRoute(
          title: brandTitle,
          initialParams: ProductParams(brandId: id),
        );
      case BannerRedirectKind.offers:
        return const AllOffersRoute();
      case BannerRedirectKind.productList:
        return AllProductsRoute(
          title: productsTitle,
          initialParams: ProductParams(page: 1, ids: ids),
          fromHome: fromHome,
        );
      case BannerRedirectKind.external:
        return null;
    }
  }
}

Future<bool> openBannerLink(BuildContext context, BannersModel banner) async {
  final link = BannerLink.resolve(banner);
  if (link == null || !context.mounted) return false;

  final brandTitle = banner.title?.trim();
  final page = link.route(
    productsTitle: context.localizations.products,
    brandTitle: brandTitle == null || brandTitle.isEmpty
        ? context.localizations.brand
        : brandTitle,
  );
  if (page != null) {
    await context.router.push(page);
    return true;
  }

  final uri = link.uri;
  if (uri == null) return false;
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    return false;
  }
}

BannerRedirectKind _kindFor(String type) {
  return switch (type) {
    'product' => BannerRedirectKind.product,
    'category' => BannerRedirectKind.category,
    _ => BannerRedirectKind.brand,
  };
}

int? _positiveId(num? id) {
  if (id == null || !id.isFinite || id < 1 || id != id.toInt()) return null;
  return id.toInt();
}

Uri? _externalUri(String? raw) {
  final value = raw?.trim();
  if (value == null || value.isEmpty) return null;
  final uri = Uri.tryParse(value);
  if (uri == null || !uri.hasScheme || uri.host.isEmpty) return null;
  if (uri.scheme != 'http' && uri.scheme != 'https') return null;
  return uri;
}
