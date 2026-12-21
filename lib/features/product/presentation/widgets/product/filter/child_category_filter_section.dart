import 'package:bond/core/extensions/app_localizations_extension.dart';
import 'package:bond/core/global_models/generic_model.dart';
import 'package:bond/core/services/network/error/failures.dart';
import 'package:dartz/dartz.dart' show Either;
import 'package:flutter/material.dart';

import '../../active_substance/substance_loading_shimmer.dart';
import 'filter_chip_widget.dart';
import 'filter_section_title.dart';

class ChildCategoryFilterSection extends StatefulWidget {
  const ChildCategoryFilterSection({
    super.key,
    required this.title,
    required this.load,
    required this.selectedId,
    required this.onSelected,
  });

  final String title;
  final Future<Either<Failure, List<GenericModel>>> Function() load;
  final int? selectedId;
  final ValueChanged<int?>? onSelected;

  @override
  State<ChildCategoryFilterSection> createState() =>
      _ChildCategoryFilterSectionState();
}

class _ChildCategoryFilterSectionState
    extends State<ChildCategoryFilterSection> {
  late Future<Either<Failure, List<GenericModel>>> _options = widget.load();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Either<Failure, List<GenericModel>>>(
      future: _options,
      builder: (context, snapshot) {
        final Widget body;
        if (snapshot.connectionState != ConnectionState.done) {
          body = const SubstanceLoadingShimmer();
        } else {
          final options = snapshot.data?.fold<List<GenericModel>?>(
            (_) => null,
            (items) => items,
          );
          if (options == null) {
            body = TextButton(
              onPressed: () => setState(() => _options = widget.load()),
              child: Text(context.localizations.discoveryTryAgain),
            );
          } else if (options.isEmpty) {
            return const SizedBox.shrink();
          } else {
            body = Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilterChipWidget(
                  label: context.localizations.all,
                  isSelected: widget.selectedId == null,
                  onTap: widget.onSelected == null
                      ? null
                      : () => widget.onSelected!(null),
                ),
                for (final option in options)
                  if (option.id != null)
                    FilterChipWidget(
                      label: option.title ?? '',
                      isSelected: widget.selectedId == option.id,
                      onTap: widget.onSelected == null
                          ? null
                          : () => widget.onSelected!(
                              option.id == widget.selectedId ? null : option.id,
                            ),
                    ),
              ],
            );
          }
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FilterSectionTitle(title: widget.title),
            body,
            const SizedBox(height: 16),
          ],
        );
      },
    );
  }
}
