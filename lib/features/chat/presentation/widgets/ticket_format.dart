import 'package:bond/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

String ticketLocale(BuildContext context) {
  return Localizations.localeOf(context).languageCode;
}

DateTime? parseTicketTime(String? raw) {
  final value = raw?.trim();
  if (value == null || value.isEmpty) return null;
  return DateTime.tryParse(value) ??
      DateTime.tryParse(value.replaceFirst(' ', 'T'));
}

String ticketStatusLabel(S localization, String? status) {
  switch (status?.trim().toLowerCase()) {
    case 'open':
      return localization.ticketOpen;
    case 'pending':
      return localization.ticketPending;
    case 'closed':
      return localization.ticketClosed;
    case 'in_progress':
      return localization.ticketInProgress;
    default:
      return status?.trim() ?? '';
  }
}

Color ticketStatusColor(String? status, Color fallback) {
  switch (status?.trim().toLowerCase()) {
    case 'open':
      return const Color(0xFF22C55E);
    case 'pending':
      return const Color(0xFFF59E0B);
    case 'closed':
      return const Color(0xFF6B7280);
    case 'in_progress':
      return const Color(0xFF3B82F6);
    default:
      return fallback;
  }
}

String formatTicketClock(DateTime? time, String locale) {
  if (time == null) return '';
  return DateFormat.jm(locale).format(time);
}

String formatTicketDay(DateTime time, String locale, S localization) {
  final now = DateTime.now();
  final day = DateTime(time.year, time.month, time.day);
  final today = DateTime(now.year, now.month, now.day);
  if (day == today) return localization.ticketToday;
  if (day == today.subtract(const Duration(days: 1))) {
    return localization.ticketYesterday;
  }
  return DateFormat.yMMMd(locale).format(time);
}
