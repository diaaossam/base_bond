import 'package:bond/core/services/api/api_handler_mixin.dart';
import 'package:bond/features/main/data/models/banners_model.dart';
import 'package:bond/features/main/data/models/home_section_model.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/services/network/error/failures.dart';
import '../datasources/main_remote_data_source.dart';

@LazySingleton()
class MainRepositoryImpl with ApiHandlerMixin {
  final MainRemoteDataSource mainRemoteDataSource;

  MainRepositoryImpl({required this.mainRemoteDataSource});

  Future<Either<Failure, List<BannersModel>>> getAllBanners({
    List<String>? types,
    String? position,
  }) async {
    final response = await handleApi(
      () =>
          mainRemoteDataSource.getAllBanners(types: types, position: position),
    );
    return response;
  }

  Future<Either<Failure, List<HomeSectionModel>>> getHomeSections() async {
    return handleApi(() => mainRemoteDataSource.getHomeSections());
  }

  Future<Either<Failure, HomeSectionItemsPage>> getHomeSectionItems({
    required num id,
    required int page,
    int perPage = homeSectionItemsPerPage,
    String? itemType,
  }) async {
    return handleApi(
      () => mainRemoteDataSource.getHomeSectionItems(
        id: id,
        page: page,
        perPage: perPage,
        itemType: itemType,
      ),
    );
  }
}
