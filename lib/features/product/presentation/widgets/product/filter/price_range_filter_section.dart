import 'package:bond/core/extensions/app_localizations_extension.dart';
import 'package:bond/widgets/main_widget/custom_text_form_field.dart';
import 'package:flutter/material.dart';

import 'filter_section_title.dart';

class PriceRangeFilterSection extends StatelessWidget {
  const PriceRangeFilterSection({
    super.key,
    required this.priceFromController,
    required this.priceToController,
    this.error,
  });

  final TextEditingController priceFromController;
  final TextEditingController priceToController;
  final String? error;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FilterSectionTitle(title: context.localizations.priceRange),
        Row(
          children: [
            Expanded(
              child: CustomTextFormField(
                controller: priceFromController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                hintText: context.localizations.minPrice,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: CustomTextFormField(
                controller: priceToController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                hintText: context.localizations.maxPrice,
              ),
            ),
          ],
        ),
        if (error != null)
          Text(
            error!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
      ],
    );
  }
}
