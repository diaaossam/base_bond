import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/bloc/helper/base_state.dart';
import '../../../../../../core/extensions/app_localizations_extension.dart';
import '../../../../../../widgets/main_widget/app_text.dart';
import '../../../cubit/quote/quote_cubit.dart';
import '../../../cubit/quote/quote_state_data.dart';

class QuoteLinePrices extends StatelessWidget {
  final num? productId;
  final num? bundleId;
  final Map<num, String> titles;
  const QuoteLinePrices({
    super.key,
    this.productId,
    this.bundleId,
    this.titles = const {},
  });

  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<QuoteCubit, BaseState<QuoteStateData>>(
    builder: (context, state) {
      final data = state.data!;
      if (productId == null && bundleId == null) return const SizedBox.shrink();
      final lines = bundleId == null
          ? data.productLines(productId!)
          : data.bundleLines(bundleId!);
      if (!data.isCurrent) {
        return AppText(text: context.localizations.quoteUpdating, textSize: 10);
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final line in lines)
            if (line.totalPrice != null)
              AppText(
                text:
                    '${titles[line.productId] == null ? '' : '${titles[line.productId]}: '}${line.totalPrice} ${context.localizations.egp}',
                textSize: 11,
                fontWeight: FontWeight.w600,
              ),
        ],
      );
    },
  );
}
