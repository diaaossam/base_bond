import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/bloc/helper/base_state.dart';
import '../../../../core/services/network/error/failures.dart';
import '../../data/models/response/bundle_model.dart';
import '../../data/models/response/promotion_model.dart';
import '../../data/repositories/promotions_repository_impl.dart';

abstract class DiscoveryDetailsCubit<T> extends Cubit<BaseState<T>> {
  DiscoveryDetailsCubit() : super(BaseState.initial());
  int _revision = 0;
  num? _id;
  Future<Either<Failure, T?>> fetch(num id);
  Future<void> load(num id, {bool refresh = false}) async {
    if (!refresh && _id == id && !state.isInitial) return;
    _id = id;
    final revision = ++_revision;
    emit(BaseState.loading());
    final result = await fetch(id);
    if (isClosed || revision != _revision) return;
    result.fold(
      (failure) => emit(BaseState.failure(error: failure)),
      (item) => emit(BaseState<T>(status: BaseStatus.success, data: item)),
    );
  }
}

@injectable
class PromotionDetailsCubit extends DiscoveryDetailsCubit<PromotionModel> {
  final PromotionsRepositoryImpl repository;
  PromotionDetailsCubit(this.repository);
  @override
  Future<Either<Failure, PromotionModel?>> fetch(num id) =>
      repository.getPromotionDetails(id: id);
}

@injectable
class BundleDetailsCubit extends DiscoveryDetailsCubit<BundleModel> {
  final PromotionsRepositoryImpl repository;
  BundleDetailsCubit(this.repository);
  @override
  Future<Either<Failure, BundleModel?>> fetch(num id) =>
      repository.getBundleDetails(id: id);
}
