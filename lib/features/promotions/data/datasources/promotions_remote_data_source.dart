import 'package:injectable/injectable.dart';

import '../../../../core/global_models/paginated_response.dart';
import '../../../../core/global_models/pagination_params.dart';
import '../../../../core/services/api/api_language_headers.dart';
import '../../../../core/services/api/dio_consumer.dart';
import '../../../../core/services/api/end_points.dart';
import '../../../product/data/models/response/product_model.dart';
import '../models/request/promotion_params.dart';
import '../models/response/bundle_model.dart';
import '../models/response/promotion_model.dart';

abstract class PromotionsRemoteDataSource {
  Future<PaginatedResponse<PromotionModel>> getPromotions(
    PromotionParams params,
  );
  Future<PromotionModel?> getPromotionDetails(num id);
  Future<PaginatedResponse<ProductModel>> getPromotionProducts(
    num id,
    PromotionProductsParams params,
  );
  Future<PaginatedResponse<BundleModel>> getBundles(PaginationParams params);
  Future<BundleModel?> getBundleDetails(num id);
}

@Injectable(as: PromotionsRemoteDataSource)
class PromotionsRemoteDataSourceImpl implements PromotionsRemoteDataSource {
  final DioConsumer dioConsumer;

  PromotionsRemoteDataSourceImpl({required this.dioConsumer});

  @override
  Future<PaginatedResponse<PromotionModel>> getPromotions(
    PromotionParams params,
  ) async => await dioConsumer
      .get<PaginatedResponse<PromotionModel>>(EndPoints.promotions)
      .params(params.toJson())
      .headers(ApiLanguageHeaders.arabicOrEnglish())
      .factory(
        (json) => PaginatedResponse.fromJson(json, PromotionModel.fromJson),
      )
      .execute();

  @override
  Future<PromotionModel?> getPromotionDetails(num id) async => await dioConsumer
      .get<PromotionModel?>(EndPoints.promotionDetails(id))
      .headers(ApiLanguageHeaders.arabicOrEnglish())
      .factory(
        (json) => json['data'] == null
            ? null
            : PromotionModel.fromJson(json['data'] as Map<String, dynamic>),
      )
      .execute();

  @override
  Future<PaginatedResponse<ProductModel>> getPromotionProducts(
    num id,
    PromotionProductsParams params,
  ) async => await dioConsumer
      .get<PaginatedResponse<ProductModel>>(EndPoints.promotionProducts(id))
      .params(params.toJson())
      .headers(ApiLanguageHeaders.arabicOrEnglish())
      .factory(
        (json) => PaginatedResponse.fromJson(
          json,
          (product) => ProductModel.fromJson(json: product, isRemote: true),
        ),
      )
      .execute();

  @override
  Future<PaginatedResponse<BundleModel>> getBundles(
    PaginationParams params,
  ) async => await dioConsumer
      .get<PaginatedResponse<BundleModel>>(EndPoints.bundles)
      .params(params.toJson())
      .headers(ApiLanguageHeaders.arabicOrEnglish())
      .factory((json) => PaginatedResponse.fromJson(json, BundleModel.fromJson))
      .execute();

  @override
  Future<BundleModel?> getBundleDetails(num id) async => await dioConsumer
      .get<BundleModel?>(EndPoints.bundleDetails(id))
      .headers(ApiLanguageHeaders.arabicOrEnglish())
      .factory(
        (json) => json['data'] == null
            ? null
            : BundleModel.fromJson(json['data'] as Map<String, dynamic>),
      )
      .execute();
}
