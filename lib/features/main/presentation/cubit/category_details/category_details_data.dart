import 'package:bond/core/bloc/helper/base_state.dart';
import 'package:bond/core/global_models/generic_model.dart';
import 'package:bond/features/main/data/models/category_model.dart';
import 'package:bond/features/product/data/models/request/product_params.dart';

class CategoryDetailsData {
  final BaseState<List<CategoryModel>> catalog;
  final CategoryModel? category;
  final BaseState<List<GenericModel>> subcategories;
  final int? expandedSubcategoryId;
  final BaseState<List<GenericModel>> divisions;

  const CategoryDetailsData({
    this.catalog = const BaseState(),
    this.category,
    this.subcategories = const BaseState(),
    this.expandedSubcategoryId,
    this.divisions = const BaseState(),
  });

  ProductParams? productScope({int? subcategoryId, int? divisionId}) {
    final categoryId = category?.id?.toInt();
    if (categoryId == null) return null;
    return ProductParams(
      categoryId: categoryId,
      subCategoryId: subcategoryId,
      divisionId: divisionId,
    );
  }
}
