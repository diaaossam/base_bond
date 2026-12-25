import 'package:bloc/bloc.dart';
import 'package:bond/core/bloc/helper/base_state.dart';
import 'package:bond/core/global_models/generic_model.dart';
import 'package:bond/features/main/data/models/category_model.dart';
import 'package:bond/features/product/data/repositories/product_repository_impl.dart';
import 'package:injectable/injectable.dart';

import 'category_details_data.dart';

@Injectable()
class CategoryDetailsCubit extends Cubit<CategoryDetailsData> {
  final ProductRepositoryImpl productRepositoryImpl;

  CategoryDetailsCubit(this.productRepositoryImpl)
    : super(const CategoryDetailsData());

  BaseState<List<CategoryModel>> _catalog = const BaseState();
  CategoryModel? _category;
  final _subcategories = <num, BaseState<List<GenericModel>>>{};
  final _expanded = <num, int?>{};
  final _divisions = <(num, int), BaseState<List<GenericModel>>>{};

  Future<void> load({CategoryModel? initialCategory}) async {
    if (_catalog.isLoading || _catalog.isSuccess) return;

    _catalog = BaseState.loading();
    if (initialCategory?.id != null) selectCategory(initialCategory!);
    _publish();

    final result = await productRepositoryImpl.getCategories();
    if (isClosed) return;

    result.fold((error) => _catalog = BaseState.failure(error: error), (
      categories,
    ) {
      final selectable = categories.where((node) => node.id != null).toList();
      final selected = _category;
      if (selected != null) {
        _category = selectable
            .where((node) => node.id == selected.id)
            .firstOrNull;
        if (_category == null) {
          _category = selected;
          selectable.insert(0, selected);
        }
      }
      _catalog = BaseState.success(data: selectable);
      if (_category == null && selectable.isNotEmpty) {
        selectCategory(selectable.first);
      }
    });
    _publish();
  }

  void selectCategory(CategoryModel category) {
    final id = category.id;
    if (id == null || _category?.id == id) return;
    _category = category;
    loadSubcategories();
  }

  Future<void> loadSubcategories() async {
    final id = _category?.id;
    if (id == null) return;
    final cached = _subcategories[id];
    if (cached?.isLoading == true || cached?.isSuccess == true) {
      _publish();
      if (state.divisions.isInitial) loadDivisions();
      return;
    }

    _subcategories[id] = BaseState.loading();
    _publish();
    final result = await productRepositoryImpl.getSubcategory(id: id);
    if (isClosed) return;

    result.fold(
      (error) => _subcategories[id] = BaseState.failure(error: error),
      (nodes) {
        final selectable = nodes.where((node) => node.id != null).toList();
        _subcategories[id] = BaseState.success(data: selectable);
        _expanded[id] = selectable.firstOrNull?.id;
      },
    );
    if (_category?.id == id) {
      _publish();
      loadDivisions();
    }
  }

  void toggleSubcategory(int id) {
    final categoryId = _category?.id;
    if (categoryId == null) return;
    _expanded[categoryId] = _expanded[categoryId] == id ? null : id;
    _publish();
    loadDivisions();
  }

  Future<void> loadDivisions() async {
    final categoryId = _category?.id;
    final subcategoryId = _expanded[categoryId];
    if (categoryId == null || subcategoryId == null) return;
    final key = (categoryId, subcategoryId);
    final cached = _divisions[key];
    if (cached?.isLoading == true || cached?.isSuccess == true) return;

    _divisions[key] = BaseState.loading();
    _publish();
    final result = await productRepositoryImpl.getSubDivision(
      id: subcategoryId,
      categoryId: categoryId,
    );
    if (isClosed) return;

    _divisions[key] = result.fold(
      (error) => BaseState.failure(error: error),
      (nodes) => BaseState.success(
        data: nodes.where((node) => node.id != null).toList(),
      ),
    );
    if (_category?.id == categoryId && _expanded[categoryId] == subcategoryId) {
      _publish();
    }
  }

  void _publish() {
    final id = _category?.id;
    final expandedId = _expanded[id];
    emit(
      CategoryDetailsData(
        catalog: _catalog,
        category: _category,
        subcategories: _subcategories[id] ?? const BaseState(),
        expandedSubcategoryId: expandedId,
        divisions: _divisions[(id, expandedId)] ?? const BaseState(),
      ),
    );
  }
}
