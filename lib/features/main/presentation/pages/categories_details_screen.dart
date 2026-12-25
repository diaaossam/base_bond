import 'package:auto_route/annotations.dart';
import 'package:bond/features/main/data/models/category_model.dart';
import 'package:flutter/material.dart';

import '../widget/category_details/category_browser.dart';

@RoutePage()
class CategoriesDetailsScreen extends StatelessWidget {
  final CategoryModel category;

  const CategoriesDetailsScreen({super.key, required this.category});

  @override
  Widget build(BuildContext context) =>
      CategoryBrowser(initialCategory: category);
}
