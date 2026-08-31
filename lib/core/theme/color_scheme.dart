/// Custom color scheme for Cotton Trader.
///
/// Uses a warm amber/gold seed color (#B8860B) inspired by cotton bales.
/// Provides both light and dark color schemes.
library;

import 'package:flutter/material.dart';

/// Seed color: warm amber/gold reminiscent of cotton bales.
const Color kSeedColor = Color(0xFFB8860B);

/// Additional semantic colors used across the app.
class AppColors {
  // Semantic colors for financial context
  static const Color profit = Color(0xFF2E7D32);       // Green — profit/receivable
  static const Color loss = Color(0xFFC62828);          // Red — loss/payable
  static const Color pending = Color(0xFFE65100);       // Orange — pending
  static const Color paid = Color(0xFF2E7D32);          // Green — paid
  static const Color partial = Color(0xFFF9A825);       // Amber — partially paid

  // Chart colors
  static const Color chartSale = Color(0xFF42A5F5);     // Blue — sales
  static const Color chartPurchase = Color(0xFFEF5350); // Red — purchases
  static const Color chartProfit = Color(0xFF66BB6A);   // Green — profit

  // Status badge colors
  static const Color statusPending = Color(0xFFFFF3E0);
  static const Color statusPendingText = Color(0xFFE65100);
  static const Color statusPartial = Color(0xFFFFF8E1);
  static const Color statusPartialText = Color(0xFFF9A825);
  static const Color statusPaid = Color(0xFFE8F5E9);
  static const Color statusPaidText = Color(0xFF2E7D32);

  AppColors._();
}

/// Creates the light color scheme.
ColorScheme lightColorScheme() {
  return ColorScheme.fromSeed(
    seedColor: kSeedColor,
    brightness: Brightness.light,
  );
}

/// Creates the dark color scheme.
ColorScheme darkColorScheme() {
  return ColorScheme.fromSeed(
    seedColor: kSeedColor,
    brightness: Brightness.dark,
  );
}
