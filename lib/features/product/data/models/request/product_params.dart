import 'package:equatable/equatable.dart';

class ProductParams extends Equatable {
  static const bestDealsSort = 'best_deals';
  static const _unchanged = Object();

  ProductParams({
    this.page = 1,
    String? search,
    String? sortBy,
    this.categoryId,
    this.subCategoryId,
    this.divisionId,
    this.brandId,
    this.activeSubstanceId,
    this.priceFrom,
    this.priceTo,
    bool? isFeatured,
    bool? isNewArrival,
    bool? isBestSeller,
    List<num>? ids,
    this.perPage,
  }) : search = _nonEmpty(search),
       sortBy = _nonEmpty(sortBy),
       isFeatured = isFeatured == true ? true : null,
       isNewArrival = isNewArrival == true ? true : null,
       isBestSeller = isBestSeller == true ? true : null,
       ids = ids == null || ids.isEmpty ? null : List<num>.unmodifiable(ids) {
    if (page < 1) throw ArgumentError.value(page, 'page');
    if (perPage != null && perPage! < 1) {
      throw ArgumentError.value(perPage, 'perPage');
    }
    if (!isValidPriceRange(priceFrom, priceTo)) {
      throw ArgumentError('Invalid product price range');
    }
  }

  final int page;
  final String? search;
  final String? sortBy;
  final int? categoryId;
  final int? subCategoryId;
  final int? divisionId;
  final int? brandId;
  final int? activeSubstanceId;
  final num? priceFrom;
  final num? priceTo;
  final bool? isFeatured;
  final bool? isNewArrival;
  final bool? isBestSeller;
  final List<num>? ids;
  final int? perPage;

  static String? _nonEmpty(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  static bool isValidPriceRange(num? from, num? to) =>
      (from == null || (from.isFinite && from >= 0)) &&
      (to == null || (to.isFinite && to >= 0)) &&
      (from == null || to == null || from <= to);

  static T? _update<T>(Object? value, T? current) =>
      identical(value, _unchanged) ? current : value as T?;

  ProductParams copyWith({
    int? page,
    Object? search = _unchanged,
    Object? sortBy = _unchanged,
    Object? categoryId = _unchanged,
    Object? subCategoryId = _unchanged,
    Object? divisionId = _unchanged,
    Object? brandId = _unchanged,
    Object? activeSubstanceId = _unchanged,
    Object? priceFrom = _unchanged,
    Object? priceTo = _unchanged,
    Object? isFeatured = _unchanged,
    Object? isNewArrival = _unchanged,
    Object? isBestSeller = _unchanged,
    Object? ids = _unchanged,
    Object? perPage = _unchanged,
  }) => ProductParams(
    page: page ?? this.page,
    search: _update<String>(search, this.search),
    sortBy: _update<String>(sortBy, this.sortBy),
    categoryId: _update<int>(categoryId, this.categoryId),
    subCategoryId: _update<int>(subCategoryId, this.subCategoryId),
    divisionId: _update<int>(divisionId, this.divisionId),
    brandId: _update<int>(brandId, this.brandId),
    activeSubstanceId: _update<int>(activeSubstanceId, this.activeSubstanceId),
    priceFrom: _update<num>(priceFrom, this.priceFrom),
    priceTo: _update<num>(priceTo, this.priceTo),
    isFeatured: _update<bool>(isFeatured, this.isFeatured),
    isNewArrival: _update<bool>(isNewArrival, this.isNewArrival),
    isBestSeller: _update<bool>(isBestSeller, this.isBestSeller),
    ids: _update<List<num>>(ids, this.ids),
    perPage: _update<int>(perPage, this.perPage),
  );

  ProductParams withCategory(int? id) => id == categoryId
      ? this
      : copyWith(categoryId: id, subCategoryId: null, divisionId: null);

  ProductParams withSubCategory(int? id) => id == subCategoryId
      ? this
      : copyWith(subCategoryId: id, divisionId: null);

  Map<String, dynamic> toJson() => {
    'page': page,
    if (search != null) 'search': search,
    if (sortBy != null) 'sort': sortBy,
    if (categoryId != null) 'category_id': categoryId,
    if (subCategoryId != null) 'sub_category_id': subCategoryId,
    if (divisionId != null) 'division_category_id': divisionId,
    if (brandId != null) 'brand_id': brandId,
    if (activeSubstanceId != null) 'active_substance_id': activeSubstanceId,
    if (priceFrom != null) 'price_from': priceFrom,
    if (priceTo != null) 'price_to': priceTo,
    if (isFeatured == true) 'is_featured': 1,
    if (isNewArrival == true) 'is_new_arrival': 1,
    if (isBestSeller == true) 'is_best_seller': 1,
    if (ids != null) 'ids[]': ids,
    if (perPage != null) 'perPage': perPage,
  };

  @override
  List<Object?> get props => [toJson()];
}
