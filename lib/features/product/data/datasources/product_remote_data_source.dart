import 'package:bond/core/global_models/paginated_response.dart';
import 'package:bond/features/product/data/models/request/product_params.dart';
import 'package:bond/features/product/data/models/response/product_model.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/services/api/api_language_headers.dart';
import '../../../../core/global_models/generic_model.dart';
import '../../../../core/services/api/dio_consumer.dart';
import '../../../../core/services/api/end_points.dart';
import '../../../main/data/models/category_model.dart';
import '../models/request/compare_products_params.dart';
import '../models/response/brand_model.dart';
import '../models/response/product_comparison_model.dart';

abstract class ProductRemoteDataSource {
  Future<List<ProductModel>> getProducts(ProductParams params);

  Future<PaginatedResponse<ProductModel>> getProductPage(ProductParams params);

  Future<ProductModel> getProductDetails(num id);

  Future<List<ProductModel>> getSimilarProducts(num id);

  Future<List<CategoryModel>> getCategories();

  Future<List<GenericModel>> getSubCategories({required num id});

  Future<List<GenericModel>> getSubDivision({
    required num id,
    required num categoryId,
  });

  Future<List<BrandModel>> getBrands({bool? featured, bool? hasProducts});

  Future<List<GenericModel>> getActiveSubstances();

  Future<String> toggleWishList(num productId);

  Future<List<ProductModel>> getWishList();

  Future<Unit> notifyWhenAvailable(num productId);

  Future<ProductComparison> compareProducts(List<num> ids);
}

const int similarProductsLimit = 10;

List<ProductModel> parseSimilarProducts(Map<String, dynamic> json) {
  if (json['data'] is! List) return const [];
  return ProductModel.fromJsonList(json);
}

@Injectable(as: ProductRemoteDataSource)
class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  final DioConsumer dioConsumer;

  ProductRemoteDataSourceImpl({required this.dioConsumer});

  @override
  Future<List<ProductModel>> getProducts(ProductParams params) async =>
      (await getProductPage(params)).data;

  @override
  Future<PaginatedResponse<ProductModel>> getProductPage(
    ProductParams params,
  ) async {
    return await dioConsumer
        .get<PaginatedResponse<ProductModel>>(EndPoints.products)
        .headers(ApiLanguageHeaders.arabicOrEnglish())
        .params(params.toJson())
        .factory(_parseProductPage)
        .execute();
  }

  PaginatedResponse<ProductModel> _parseProductPage(Map<String, dynamic> json) {
    final meta = json['meta'];
    final pagination = meta is Map<String, dynamic> ? meta : json;
    return PaginatedResponse(
      data: ProductModel.fromJsonList(json),
      pageNumber: _readInt(pagination['current_page'] ?? json['pageNumber']),
      totalPages: _readInt(pagination['last_page'] ?? json['totalPages']),
      totalDataCount: _readInt(pagination['total'] ?? json['totalDataCount']),
    );
  }

  int? _readInt(Object? value) => int.tryParse(value.toString());

  @override
  Future<List<CategoryModel>> getCategories() async {
    return await dioConsumer
        .get(EndPoints.categories)
        .factory(CategoryModel.fromJsonList)
        .execute();
  }

  @override
  Future<List<BrandModel>> getBrands({
    bool? featured,
    bool? hasProducts,
  }) async {
    return await dioConsumer
        .get(EndPoints.brands)
        .params(
          BrandParams(featured: featured, hasProducts: hasProducts).toJson(),
        )
        .factory(BrandModel.fromJsonList)
        .execute();
  }

  @override
  Future<ProductModel> getProductDetails(num id) async {
    return await dioConsumer
        .get("${EndPoints.products}/$id")
        .headers(ApiLanguageHeaders.arabicOrEnglish())
        .factory(
          (json) => ProductModel.fromJson(
            json: json['data'] is Map<String, dynamic>
                ? json['data'] as Map<String, dynamic>
                : json,
            isRemote: true,
          ),
        )
        .execute();
  }

  @override
  Future<List<ProductModel>> getSimilarProducts(num id) async {
    final data = await dioConsumer
        .get<List<ProductModel>>(EndPoints.similarProducts(id))
        .headers(ApiLanguageHeaders.arabicOrEnglish())
        .params(const {'limit': similarProductsLimit})
        .factory(parseSimilarProducts)
        .execute();
    return data;
  }

  @override
  Future<String> toggleWishList(num productId) async {
    return await dioConsumer
        .post("${EndPoints.favourites}/$productId/toggle")
        .factory((json) => json['message'])
        .execute();
  }

  @override
  Future<List<ProductModel>> getWishList() async {
    final data = await dioConsumer
        .get<List<ProductModel>>(EndPoints.favourites)
        .headers(ApiLanguageHeaders.arabicOrEnglish())
        .factory(ProductModel.fromJsonList)
        .execute();

    return data;
  }

  @override
  Future<List<GenericModel>> getActiveSubstances() async {
    final data = await dioConsumer
        .get<List<GenericModel>>(EndPoints.activeSubstances)
        .factory(GenericModel.fromJsonList)
        .execute();

    return data;
  }

  @override
  Future<List<GenericModel>> getSubCategories({required num id}) async {
    final data = await dioConsumer
        .get<List<GenericModel>>(EndPoints.subCategory)
        .params({"category_id": id})
        .factory(GenericModel.fromJsonList)
        .execute();

    return data;
  }

  @override
  Future<List<GenericModel>> getSubDivision({
    required num id,
    required num categoryId,
  }) async {
    final data = await dioConsumer
        .get<List<GenericModel>>(EndPoints.subDivision)
        .params({"category_id": categoryId, "sub_category_id": id})
        .factory(GenericModel.fromJsonList)
        .execute();

    return data;
  }

  @override
  Future<ProductComparison> compareProducts(List<num> ids) async {
    final data = await dioConsumer
        .get<ProductComparison>(EndPoints.productCompare)
        .headers(ApiLanguageHeaders.arabicOrEnglish())
        .params(CompareProductsParams(ids).toJson())
        .factory(ProductComparison.fromJson)
        .execute();
    return data;
  }

  @override
  Future<Unit> notifyWhenAvailable(num productId) async {
    await dioConsumer
        .post(EndPoints.notifyWhenAvailable(productId))
        .factory((json) => null)
        .execute();
    return unit;
  }
}
