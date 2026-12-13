import 'package:injectable/injectable.dart';
import '../../../../core/services/api/api_language_headers.dart';
import '../../../../core/services/api/dio_consumer.dart';
import '../../../../core/services/api/end_points.dart';
import '../models/banners_model.dart';
import '../models/home_section_model.dart';

abstract class MainRemoteDataSource {
  Future<List<BannersModel>> getAllBanners({
    List<String>? types,
    String? position,
  });

  Future<List<HomeSectionModel>> getHomeSections();

  Future<HomeSectionItemsPage> getHomeSectionItems({
    required num id,
    required int page,
    int perPage = homeSectionItemsPerPage,
    String? itemType,
  });
}

@Injectable(as: MainRemoteDataSource)
class MainRemoteDataSourceImpl implements MainRemoteDataSource {
  final DioConsumer dioConsumer;

  MainRemoteDataSourceImpl({required this.dioConsumer});

  @override
  Future<List<BannersModel>> getAllBanners({
    List<String>? types,
    String? position,
  }) async {
    return await dioConsumer
        .get(EndPoints.sliders)
        .params(
          BannerParams(types: types ?? const [], position: position).toJson(),
        )
        .factory(BannersModel.fromJsonList)
        .execute();
  }

  @override
  Future<List<HomeSectionModel>> getHomeSections() async {
    return await dioConsumer
        .get(EndPoints.homeSections)
        .headers(ApiLanguageHeaders.arabicOrEnglish())
        .factory(HomeSectionModel.fromJsonList)
        .execute();
  }

  @override
  Future<HomeSectionItemsPage> getHomeSectionItems({
    required num id,
    required int page,
    int perPage = homeSectionItemsPerPage,
    String? itemType,
  }) async {
    return await dioConsumer
        .get(EndPoints.homeSectionItems(id))
        .headers(ApiLanguageHeaders.arabicOrEnglish())
        .params(HomeSectionItemsParams(page: page, perPage: perPage).toJson())
        .factory(
          (json) => HomeSectionItemsPage.fromJson(json, fallbackType: itemType),
        )
        .execute();
  }
}
