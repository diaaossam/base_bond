import 'package:intl/intl.dart';

/// Keeps piastres visible while allowing whole prices without trailing zeros.
String formatPrice(
  num? amount, {
  int minimumFractionDigits = 0,
  bool useGrouping = false,
}) {
  final formatter = NumberFormat.decimalPatternDigits(decimalDigits: 2)
    ..minimumFractionDigits = minimumFractionDigits;
  if (!useGrouping) formatter.turnOffGrouping();
  return formatter.format(amount ?? 0);
}
