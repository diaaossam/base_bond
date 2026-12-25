import 'package:auto_route/annotations.dart';
import 'package:flutter/material.dart';

import '../widget/category_details/category_browser.dart';

@RoutePage()
class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) => const CategoryBrowser();
}
