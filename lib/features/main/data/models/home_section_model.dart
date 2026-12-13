import 'package:bond/features/product/data/models/response/brand_model.dart';
import 'package:bond/features/product/data/models/response/product_model.dart';
import 'package:bond/features/promotions/data/models/response/bundle_model.dart';

const homeSectionProductType = 'product';
const homeSectionBundleType = 'bundle';
const homeSectionBrandType = 'brand';
const homeSectionItemsPerPage = 20;
const homeSectionFirstRequestPage = 1;

class HomeSectionModel {
  const HomeSectionModel({
    this.id,
    this.title,
    this.source,
    this.itemType,
    this.products = const [],
    this.bundles = const [],
    this.brands = const [],
  });

  final num? id;
  final String? title;
  final String? source;
  final String? itemType;
  final List<ProductModel> products;
  final List<BundleModel> bundles;
  final List<BrandModel> brands;

  bool get isProduct => itemType == homeSectionProductType;

  bool get isBundle => itemType == homeSectionBundleType;

  bool get isBrand => itemType == homeSectionBrandType;

  bool get isRenderable => switch (itemType) {
    homeSectionProductType => products.isNotEmpty,
    homeSectionBundleType => bundles.isNotEmpty,
    homeSectionBrandType => brands.isNotEmpty,
    _ => false,
  };

  bool get canOpenAll => id != null && id! > 0 && isRenderable;

  String get displayTitle => title?.trim() ?? '';

  factory HomeSectionModel.fromJson(Map<String, dynamic> json) {
    final itemType = _text(json['item_type'])?.toLowerCase();
    final rawItems = json['items'];
    final items = rawItems is List ? rawItems : const [];
    return HomeSectionModel(
      id: _number(json['id']),
      title: _text(json['title']),
      source: _text(json['source']),
      itemType: itemType,
      products: itemType == homeSectionProductType
          ? _parse(
              items,
              (item) => ProductModel.fromJson(json: item, isRemote: true),
            )
          : const [],
      bundles: itemType == homeSectionBundleType
          ? _parse(items, BundleModel.fromJson)
          : const [],
      brands: itemType == homeSectionBrandType
          ? _parse(items, BrandModel.fromJson)
          : const [],
    );
  }

  static List<HomeSectionModel> fromJsonList(Map<String, dynamic> response) {
    final data = response['data'];
    if (data is! List) return const [];
    return data
        .whereType<Map>()
        .map(
          (item) => HomeSectionModel.fromJson(Map<String, dynamic>.from(item)),
        )
        .toList();
  }

  static List<HomeSectionModel> visible(List<HomeSectionModel> sections) =>
      sections.where((section) => section.isRenderable).toList();
}

class HomeSectionItemsPage {
  const HomeSectionItemsPage({
    required this.section,
    this.pageNumber,
    this.totalPages,
    this.totalDataCount,
  });

  final HomeSectionModel section;
  final int? pageNumber;
  final int? totalPages;
  final int? totalDataCount;

  factory HomeSectionItemsPage.fromJson(
    Map<String, dynamic> json, {
    String? fallbackType,
  }) {
    final sectionJson = <String, dynamic>{};
    final meta = json['meta'];
    if (meta is Map && meta['section'] is Map) {
      sectionJson.addAll(Map<String, dynamic>.from(meta['section'] as Map));
    }
    sectionJson['item_type'] ??= fallbackType;
    sectionJson['items'] = json['data'] is List ? json['data'] : const [];
    return HomeSectionItemsPage(
      section: HomeSectionModel.fromJson(sectionJson),
      pageNumber: _number(json['pageNumber'])?.toInt(),
      totalPages: _number(json['totalPages'])?.toInt(),
      totalDataCount: _number(json['totalDataCount'])?.toInt(),
    );
  }
}

class HomeSectionItemsParams {
  const HomeSectionItemsParams({
    required this.page,
    this.perPage = homeSectionItemsPerPage,
  });

  final int page;
  final int perPage;

  Map<String, dynamic> toJson() {
    if (page < 1) {
      throw ArgumentError.value(page, 'page', 'Request pages start at 1');
    }
    if (perPage < 1 || perPage > 50) {
      throw ArgumentError.value(perPage, 'perPage', 'Must be from 1 to 50');
    }
    return {'page': page, 'perPage': perPage};
  }
}

/// Response [pageNumber] is zero-based. The next request page is one-based.
int? nextHomeSectionRequestPage({int? pageNumber, int? totalPages}) {
  if (pageNumber == null || totalPages == null) return null;
  if (pageNumber < 0 || totalPages < 1) return null;
  if (pageNumber + 1 >= totalPages) return null;
  return pageNumber + 2;
}

List<T> _parse<T>(List<dynamic> items, T Function(Map<String, dynamic>) parse) {
  final parsed = <T>[];
  for (final item in items) {
    if (item is! Map) continue;
    try {
      parsed.add(parse(Map<String, dynamic>.from(item)));
    } on Object {
      continue;
    }
  }
  return parsed;
}

String? _text(dynamic value) {
  if (value is! String) return null;
  final trimmed = value.trim();
  if (trimmed.isEmpty) return null;
  return trimmed;
}

num? _number(dynamic value) {
  if (value is num) return value;
  if (value is String) return num.tryParse(value.trim());
  return null;
}
