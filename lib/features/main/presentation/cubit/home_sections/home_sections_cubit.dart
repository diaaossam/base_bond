import 'package:bloc/bloc.dart';
import 'package:bond/core/bloc/helper/base_state.dart';
import 'package:bond/features/main/data/models/home_section_model.dart';
import 'package:bond/features/main/data/repositories/main_repository_impl.dart';

class HomeSectionsCubit extends Cubit<BaseState<List<HomeSectionModel>>> {
  HomeSectionsCubit(this._repository) : super(BaseState.initial());

  final MainRepositoryImpl _repository;
  Future<void>? _active;

  Future<void> load() {
    final current = _active;
    if (current != null) return current;
    final run = _load();
    _active = run;
    return run.whenComplete(() {
      if (identical(_active, run)) _active = null;
    });
  }

  Future<void> _load() async {
    emit(BaseState.loading(data: state.data));
    final response = await _repository.getHomeSections();
    if (isClosed) return;
    response.fold(
      (failure) => emit(BaseState.failure(error: failure, data: state.data)),
      (sections) => emit(BaseState.success(data: sections)),
    );
  }
}
