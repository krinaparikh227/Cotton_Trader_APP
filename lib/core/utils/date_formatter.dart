/// Date formatting utilities for Indian business context.
library;

import 'package:intl/intl.dart';

/// Formats a date in Indian format: "19 Aug 2026".
String formatDate(DateTime date) {
  return DateFormat('dd MMM yyyy').format(date);
}

/// Formats a date in short format: "19/08/2026".
String formatDateShort(DateTime date) {
  return DateFormat('dd/MM/yyyy').format(date);
}

/// Formats a date with time: "19 Aug 2026, 10:30 AM".
String formatDateTime(DateTime date) {
  return DateFormat('dd MMM yyyy, hh:mm a').format(date);
}

/// Formats a date for invoice display: "19-08-2026".
String formatDateInvoice(DateTime date) {
  return DateFormat('dd-MM-yyyy').format(date);
}

/// Returns a relative date string.
///
/// - Today → "Today"
/// - Yesterday → "Yesterday"
/// - Within 7 days → "3 days ago"
/// - Else → "19 Aug 2026"
String formatDateRelative(DateTime date) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final dateOnly = DateTime(date.year, date.month, date.day);
  final diff = today.difference(dateOnly).inDays;

  if (diff == 0) return 'Today';
  if (diff == 1) return 'Yesterday';
  if (diff < 7) return '$diff days ago';
  return formatDate(date);
}

/// Returns the financial year string for a date.
///
/// Example: For August 2026 → "FY 2026-27"
/// For February 2027 → "FY 2026-27"
String financialYear(DateTime date) {
  final startYear = date.month >= 4 ? date.year : date.year - 1;
  final endYear = startYear + 1;
  return 'FY $startYear-${endYear.toString().substring(2)}';
}

/// Returns the greeting based on time of day.
String greeting() {
  final hour = DateTime.now().hour;
  if (hour < 12) return 'Good Morning';
  if (hour < 17) return 'Good Afternoon';
  return 'Good Evening';
}
