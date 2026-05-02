import 'package:bond/core/services/api/dio_consumer.dart';
import 'package:bond/core/services/api/end_points.dart';
import 'package:bond/features/app/data/models/branches_model.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/global_models/generic_model.dart';

abstract class AppDataSource {
  Future<List<GenericModel>> getGovernorates();

  Future<List<GenericModel>> getRegion({int? governorate});

  Future<List<BranchesModel>> getBranches();
}

@LazySingleton(as: AppDataSource)
class AppRemoteDataSourceImpl implements AppDataSource {
  final DioConsumer dioConsumer;

  AppRemoteDataSourceImpl({required this.dioConsumer});

  @override
  Future<List<GenericModel>> getGovernorates() async {
    final governorates = await dioConsumer
        .get(EndPoints.governorates)
        .factory(GenericModel.fromJsonList)
        .execute();

    return _sortByTitle(governorates);
  }

  @override
  Future<List<GenericModel>> getRegion({int? governorate}) async {
    final regions = await dioConsumer
        .get("${EndPoints.governorates}/$governorate")
        .factory(GenericModel.fromJsonCitiesList)
        .execute();

    return _sortByTitle(regions);
  }

  @override
  Future<List<BranchesModel>> getBranches() async {
    return await dioConsumer
        .get(EndPoints.pharmacyBranches)
        .factory(BranchesModel.fromJsonList)
        .execute();
  }

  List<GenericModel> _sortByTitle(List<GenericModel> items) {
    return List<GenericModel>.from(items)..sort((a, b) {
      return _normalizeSortTitle(
        a.title,
      ).compareTo(_normalizeSortTitle(b.title));
    });
  }

  String _normalizeSortTitle(String? title) {
    return (title ?? '')
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[\u064B-\u065F\u0670]'), '')
        .replaceAll(RegExp(r'[إأآٱ]'), 'ا')
        .replaceAll('ى', 'ي')
        .replaceAll('ة', 'ه')
        .replaceAll('ؤ', 'و')
        .replaceAll('ئ', 'ي')
        .replaceAll('ـ', '');
  }
}
