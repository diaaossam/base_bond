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
      final pathLink = _fromRedirectPath(banner.redirectPath);
      if (pathLink?.kind == BannerRedirectKind.productList) {
        return _productList(banner.ids);
      }
      if (pathLink != null) return pathLink;
      if (banner.ids == null || banner.ids!.isEmpty) return null;
      return _productList(banner.ids);
    }

    return fromRedirect(
      type: type,
      id: banner.redirectId,
      url: banner.redirectUrl,
      path: banner.redirectPath,
      ids: banner.ids,
    );
  }

  static BannerLink? fromRedirect({
    required String type,
    num? id,
    String? url,
    String? path,
    List<num>? ids,
  }) {
    switch (type) {
      case 'product':
      case 'category':
      case 'brand':
        final resourceId =
            _positiveId(id) ?? (id == null ? _idFromPathForType(type, path) : null);
        if (resourceId == null) return null;
        return BannerLink._(kind: _kindFor(type), id: resourceId);
      case 'offers':
        return const BannerLink._(kind: BannerRedirectKind.offers);
      case 'product_list':
        return _productList(ids);
      case 'external':
        final uri = _externalUri(url);
        if (uri == null) return null;
        return BannerLink._(kind: BannerRedirectKind.external, uri: uri);
      default:
        return null;
    }
  }

  static BannerLink _productList(List<num>? ids) => BannerLink._(
    kind: BannerRedirectKind.productList,
    ids: ids == null ? null : List<num>.unmodifiable(ids),
    fromHome: true,
  );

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

  return openExternalBannerUrl(link.uri);
}

Future<bool> openExternalBannerUrl(Uri? uri) async {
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
  if (value == null ||
      value.isEmpty ||
      RegExp(r'[\s\x00-\x1f\x7f\\]').hasMatch(value))
    return null;
  final uri = Uri.tryParse(value);
  if (uri == null ||
      !uri.hasScheme ||
      uri.host.isEmpty ||
      uri.userInfo.isNotEmpty)
    return null;
  if (uri.scheme != 'http' && uri.scheme != 'https') return null;
  return uri;
}

BannerLink? _fromRedirectPath(String? rawPath) {
  final segments = _pathSegments(rawPath);
  if (segments.isEmpty) return null;

  final head = segments.first;
  if (segments.length == 1) {
    return switch (head) {
      'offers' => const BannerLink._(kind: BannerRedirectKind.offers),
      'products' || 'product_list' => const BannerLink._(
        kind: BannerRedirectKind.productList,
        fromHome: true,
      ),
      _ => null,
    };
  }

  if (segments.length == 2) {
    final parsedId = num.tryParse(segments[1]);
    final resourceId = _positiveId(parsedId);
    if (resourceId == null) return null;
    return switch (head) {
      'product' || 'products' => BannerLink._(
        kind: BannerRedirectKind.product,
        id: resourceId,
      ),
      'category' || 'categories' => BannerLink._(
        kind: BannerRedirectKind.category,
        id: resourceId,
      ),
      'brand' || 'brands' => BannerLink._(
        kind: BannerRedirectKind.brand,
        id: resourceId,
      ),
      _ => null,
    };
  }

  return null;
}

int? _idFromPathForType(String type, String? rawPath) {
  final segments = _pathSegments(rawPath);
  if (segments.length != 2) return null;
  final head = segments.first;
  final matches = switch (type) {
    'product' => head == 'product' || head == 'products',
    'category' => head == 'category' || head == 'categories',
    'brand' => head == 'brand' || head == 'brands',
    _ => false,
  };
  if (!matches) return null;
  return _positiveId(num.tryParse(segments[1]));
}

List<String> _pathSegments(String? rawPath) {
  final value = rawPath?.trim();
  if (value == null || value.isEmpty) return const [];
  final uri = Uri.tryParse(value);
  if (uri == null || uri.hasScheme) return const [];
  return uri.pathSegments
      .map((segment) => segment.trim().toLowerCase())
      .where((segment) => segment.isNotEmpty)
      .toList(growable: false);
}
