import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart' as widgets show Localizations;
import 'package:intl/intl.dart' show NumberFormat;

import '../../../../core/extensions/app_localizations_extension.dart';
import '../../../../core/extensions/color_extensions.dart';
import '../../../../widgets/image_picker/app_image.dart';
import '../../../../widgets/main_widget/app_text.dart';

String promotionTypeLabel(BuildContext context, String? type) => switch (type) {
  'buy_x_get_y' => context.localizations.offerBuyGet,
  'buy_x_get_y_discount' => context.localizations.offerBuyDiscount,
  'spend_x_get_y' => context.localizations.offerSpendReward,
  'direct_discount' => context.localizations.offerDirectDiscount,
  _ => context.localizations.offersTitle,
};

class DiscoveryImage extends StatelessWidget {
  final String? image;
  final double height;
  final double radius;
  final BoxFit fit;
  final IconData icon;
  final Color? fill;
  final Color? ink;

  const DiscoveryImage({
    super.key,
    this.image,
    this.height = 164,
    this.radius = 16,
    this.fit = BoxFit.cover,
    this.icon = Icons.local_offer_outlined,
    this.fill,
    this.ink,
  });

  @override
  Widget build(BuildContext context) {
    Widget placeholder(BuildContext context) => ColoredBox(
      color: fill ?? context.colorScheme.primaryContainer,
      child: Center(
        child: Icon(
          icon,
          size: height <= 48 ? 20 : 32,
          color: ink ?? context.colorScheme.onPrimaryContainer,
        ),
      ),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: image?.trim().isNotEmpty == true
            ? AppImage.network(
                remoteImage: image,
                fit: fit,
                failedBuilder: placeholder,
                loadingBuilder: placeholder,
              )
            : placeholder(context),
      ),
    );
  }
}

class DiscoveryNote extends StatelessWidget {
  const DiscoveryNote({super.key, required this.note});

  final String note;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Icon(
              Icons.info_outline,
              color: colors.onPrimaryContainer,
              size: 20,
            ),
            Expanded(
              child: Text(
                note,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colors.onPrimaryContainer,
                  height: 1.45,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DiscoveryPill extends StatelessWidget {
  const DiscoveryPill({
    super.key,
    required this.label,
    required this.fill,
    required this.ink,
    this.size = 11,
  });

  final String label;
  final Color fill;
  final Color ink;
  final double size;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: fill,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      child: AppText(
        text: label,
        color: ink,
        textSize: size,
        maxLines: 1,
        fontWeight: FontWeight.w800,
      ),
    ),
  );
}

String discoveryNumber(BuildContext context, num value) =>
    (NumberFormat.decimalPatternDigits(
      locale: widgets.Localizations.localeOf(context).toString(),
      decimalDigits: 2,
    )..minimumFractionDigits = 0).format(value);

String discoveryPercent(BuildContext context, num value) =>
    NumberFormat.decimalPercentPattern(
      locale: widgets.Localizations.localeOf(context).toString(),
      decimalDigits: value == value.roundToDouble() ? 0 : 2,
    ).format(value / 100);

String discoveryMoney(BuildContext context, num value) {
  final amount =
      '${discoveryNumber(context, value)} ${context.localizations.egp}';
  return Directionality.of(context) == TextDirection.rtl
      ? '\u2068$amount\u2069'
      : amount;
}
