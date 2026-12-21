import 'package:bloc/bloc.dart';
import 'package:bond/core/bloc/helper/base_state.dart';
import 'package:injectable/injectable.dart';
import '../../../data/models/banners_model.dart';
import '../../../data/repositories/main_repository_impl.dart';

@Injectable()
class BannersCubit extends Cubit<BaseState<List<BannersModel>>> {
  final MainRepositoryImpl mainRepositoryImpl;

  int _requestSequence = 0;
  String? _inFlightKey;
  Future<void>? _inFlightRequest;

  BannersCubit(this.mainRepositoryImpl) : super(BaseState.initial()) {
    getBanners();
  }

  Future<void> getBanners({
    List<String>? types,
    String? position,
    bool forceRefresh = false,
  }) {
    final effectiveTypes = types ?? BannersModel.supportedTypes;
    final requestKey = _requestKey(effectiveTypes, position);
    if (!forceRefresh &&
        _inFlightRequest != null &&
        _inFlightKey == requestKey) {
      return _inFlightRequest!;
    }

    final requestId = ++_requestSequence;
    _inFlightKey = requestKey;
    final future = _fetchBanners(
      requestId: requestId,
      types: effectiveTypes,
      position: position,
    );
    _inFlightRequest = future;
    return future;
  }

  Future<void> _fetchBanners({
    required int requestId,
    required List<String> types,
    String? position,
  }) async {
    if (!isClosed && state.data == null) {
      emit(state.copyWith(status: BaseStatus.loading));
    }

    try {
      final response = await mainRepositoryImpl.getAllBanners(
        types: types,
        position: position,
      );
      if (isClosed || requestId != _requestSequence) return;
      response.fold(
        (failure) => emit(
          state.copyWith(status: BaseStatus.failure, error: failure.message),
        ),
        (success) =>
            emit(state.copyWith(status: BaseStatus.success, data: success)),
      );
    } finally {
      if (requestId == _requestSequence) {
        _inFlightKey = null;
        _inFlightRequest = null;
      }
    }
  }

  String _requestKey(List<String> types, String? position) {
    final normalizedTypes = types
        .map((type) => type.trim().toLowerCase())
        .where((type) => type.isNotEmpty)
        .toSet()
        .toList()
      ..sort();
    final normalizedPosition = position?.trim().toLowerCase() ?? '';
    return '${normalizedTypes.join(',')}|$normalizedPosition';
  }
}
