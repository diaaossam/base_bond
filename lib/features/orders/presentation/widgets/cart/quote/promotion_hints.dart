import 'package:auto_route/auto_route.dart';
import '../../../../../promotions/presentation/promotion_navigation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../core/extensions/app_localizations_extension.dart';
import '../../../../../../core/extensions/color_extensions.dart';
import '../../../../../../widgets/main_widget/app_text.dart';
import '../../../../data/models/response/quote_hint_model.dart';

class PromotionHints extends StatelessWidget {
  final List<QuoteHintModel> hints;
  const PromotionHints({super.key, required this.hints});

  @override
  Widget build(BuildContext context) {
    final messages = <Widget>[];
    for (final hint in hints) {
      final text = switch (hint.type) {
        'add_buy_items' when hint.count != null =>
          '${context.localizations.quoteHintBuy}: ${hint.count}',
        'add_get_items' when hint.count != null =>
          '${context.localizations.quoteHintReward}: ${hint.count}',
        'spend_more' when hint.amount != null =>
          '${context.localizations.quoteHintSpend}: ${hint.amount} ${context.localizations.egp}',
        'limit_reached' => context.localizations.quoteHintLimit,
        _ => null,
      };
      if (text == null) continue;
      final destination = hintDestination(
        id: hint.promotionId,
        type: hint.type,
      );
      messages.add(
        Padding(
          padding: EdgeInsets.only(top: 8.h),
          child: InkWell(
            onTap: destination == null
                ? null
                : () => context.router.push(destination),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.local_offer_outlined,
                  size: 18,
                  color: context.colorScheme.tertiary,
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: AppText(
                    text: [
                      if (hint.promotionTitle?.isNotEmpty == true)
                        hint.promotionTitle!,
                      text,
                    ].join('\n'),
                    textSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: messages,
    );
  }
}
