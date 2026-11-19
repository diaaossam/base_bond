import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/global_models/paginated_response.dart';
import '../../../../core/global_models/pagination_params.dart';
import '../../../../core/services/api/api_handler_mixin.dart';
import '../../../../core/services/network/error/failures.dart';
import '../../../product/data/models/response/product_model.dart';
import '../datasources/promotions_remote_data_source.dart';
import '../models/request/promotion_params.dart';
import '../models/response/bundle_model.dart';
import '../models/response/promotion_model.dart';

@LazySingleton()
class PromotionsRepositoryImpl with ApiHandlerMixin {
  final PromotionsRemoteDataSource promotionsRemoteDataSource;

  PromotionsRepositoryImpl({required this.promotionsRemoteDataSource});

  Future<Either<Failure, PaginatedResponse<PromotionModel>>> getPromotions({
    PromotionParams params = const PromotionParams(),
  }) => handleApi(() => promotionsRemoteDataSource.getPromotions(params));

  Future<Either<Failure, PromotionModel?>> getPromotionDetails({
    required num id,
  }) => handleApi(() => promotionsRemoteDataSource.getPromotionDetails(id));

  Future<Either<Failure, PaginatedResponse<ProductModel>>>
  getPromotionProducts({
    required num id,
    PromotionProductsParams params = const PromotionProductsParams(),
  }) => handleApi(
    () => promotionsRemoteDataSource.getPromotionProducts(id, params),
  );

  Future<Either<Failure, PaginatedResponse<BundleModel>>> getBundles({
    PaginationParams params = const PaginationParams(),
  }) => handleApi(() => promotionsRemoteDataSource.getBundles(params));

  Future<Either<Failure, BundleModel?>> getBundleDetails({required num id}) =>
      handleApi(() => promotionsRemoteDataSource.getBundleDetails(id));
}
