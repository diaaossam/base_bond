import 'dart:math' as math;

import 'package:bond/core/extensions/app_localizations_extension.dart';
import 'package:bond/core/extensions/color_extensions.dart';
import 'package:bond/features/product/data/models/response/product_comparison_model.dart';
import 'package:bond/features/product/data/models/response/product_model.dart';
import 'package:bond/widgets/main_widget/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'comparison_product_column.dart';

class ComparisonTable extends StatelessWidget {
  const ComparisonTable({
    super.key,
    required this.products,
    required this.rows,
    required this.onRemove,
    this.differencesOnly = false,
  });

  final List<ProductModel> products;
  final List<ComparisonRow> rows;
  final ValueChanged<ProductModel> onRemove;
  final bool differencesOnly;

  @override
  Widget build(BuildContext context) {
    final visible = visibleComparisonRows(
      rows,
      differencesOnly: differencesOnly,
    );
    final labelWidth = 108.w;
    final productWidth = 156.w;
    final tableWidth = labelWidth + productWidth * products.length;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = math.max(tableWidth, constraints.maxWidth);
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: width,
            height: constraints.maxHeight,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: SizedBox(
                width: tableWidth,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(width: labelWidth),
                        for (final product in products)
                          SizedBox(
                            width: productWidth,
                            child: ComparisonProductColumn(
                              product: product,
                              onRemove: () => onRemove(product),
                            ),
                          ),
                      ],
                    ),
                    if (visible.isEmpty && differencesOnly)
                      Padding(
                        padding: EdgeInsets.all(16.w),
                        child: AppText(
                          text: context.localizations.compareNoDifferences,
                          textSize: 12,
                        ),
                      )
                    else
                      for (final row in visible)
                        _ComparisonDataRow(
                          key: ValueKey('comparison-row-${row.key}'),
                          row: row,
                          labelWidth: labelWidth,
                          productWidth: productWidth,
                        ),
                    SizedBox(height: 24.h),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ComparisonDataRow extends StatelessWidget {
  const _ComparisonDataRow({
    super.key,
    required this.row,
    required this.labelWidth,
    required this.productWidth,
  });

  final ComparisonRow row;
  final double labelWidth;
  final double productWidth;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final highlight = row.isDifferent
        ? scheme.primary.withValues(alpha: 0.08)
        : scheme.surface;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: highlight,
        border: Border(
          top: BorderSide(color: scheme.outline.withValues(alpha: 0.45)),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: labelWidth,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 12.h),
              child: AppText(
                text: row.label,
                textSize: 11,
                fontWeight: FontWeight.w700,
                maxLines: 3,
              ),
            ),
          ),
          for (final cell in row.values)
            SizedBox(
              width: productWidth,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 12.h),
                child: _ComparisonValueText(
                  cell: cell,
                  emphasize: row.isDifferent,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ComparisonValueText extends StatelessWidget {
  const _ComparisonValueText({required this.cell, required this.emphasize});

  final ComparisonCell cell;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final l10n = context.localizations;
    final text = switch (cell.kind) {
      ComparisonValueKind.empty => '—',
      ComparisonValueKind.text => cell.text ?? '—',
      ComparisonValueKind.number => formatComparisonNumber(cell.number ?? 0),
      ComparisonValueKind.boolean =>
        cell.boolean == true ? l10n.discoveryYes : l10n.discoveryNo,
      ComparisonValueKind.list => cell.items.join('\n'),
    };
    return AppText(
      text: text,
      textSize: 11,
      maxLines: 6,
      fontWeight: emphasize ? FontWeight.w700 : FontWeight.w500,
      align: TextAlign.start,
    );
  }
}
