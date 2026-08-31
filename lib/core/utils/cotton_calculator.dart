/// Cotton-specific calculations for the trading business.
///
/// Handles candy-to-quintal rate conversion, bale-to-quintal conversion,
/// moisture/trash deductions, and gross amount calculation.
library;

import '../constants/cotton_constants.dart';

/// Result of a cotton calculation.
class CottonCalculation {
  /// Rate per quintal (₹).
  final double quintalRate;

  /// Equivalent candy rate (₹).
  final double candyRate;

  /// Number of bales.
  final int bales;

  /// Total quantity in quintals.
  final double quantityQtl;

  /// Total quantity in kilograms.
  final double quantityKg;

  /// Gross amount before GST (₹).
  final double grossAmount;

  const CottonCalculation({
    required this.quintalRate,
    required this.candyRate,
    required this.bales,
    required this.quantityQtl,
    required this.quantityKg,
    required this.grossAmount,
  });
}

/// Converts candy rate to quintal rate.
///
/// Formula: Quintal Rate = Candy Rate × 0.2812
/// (1 Candy ≈ 3.5562 Quintals)
double candyToQuintalRate(double candyRate) {
  return candyRate * kCandyToQuintalFactor;
}

/// Converts quintal rate to candy rate (reverse).
///
/// Formula: Candy Rate = Quintal Rate / 0.2812
double quintalToCandyRate(double quintalRate) {
  if (kCandyToQuintalFactor == 0) return 0;
  return quintalRate / kCandyToQuintalFactor;
}

/// Calculates total quintals from number of bales.
///
/// Uses [baleWeight] (default 1.7 Qtl per bale).
double balesToQuintals(int bales, {double baleWeight = kDefaultBaleWeightQtl}) {
  return bales * baleWeight;
}

/// Calculates total kilograms from quintals.
///
/// 1 Quintal = 100 Kg
double quintalsToKg(double quintals) {
  return quintals * 100;
}

/// Applies moisture deduction to the quantity.
///
/// [moisturePercent] is the moisture percentage to deduct.
/// Returns the adjusted quantity in quintals.
double applyMoistureDeduction(double quantityQtl, double moisturePercent) {
  return quantityQtl * (1 - moisturePercent / 100);
}

/// Applies trash deduction to the quantity.
///
/// [trashPercent] is the trash percentage to deduct.
/// Returns the adjusted quantity in quintals.
double applyTrashDeduction(double quantityQtl, double trashPercent) {
  return quantityQtl * (1 - trashPercent / 100);
}

/// Performs a complete cotton calculation.
///
/// Provide either [candyRate] or [quintalRate] — the other will be derived.
/// If both are provided, [candyRate] takes precedence.
CottonCalculation calculateCotton({
  double? candyRate,
  double? quintalRate,
  required int bales,
  double? manualQuantityQtl,
  double baleWeight = kDefaultBaleWeightQtl,
  double moistureDeduction = 0,
  double trashDeduction = 0,
}) {
  // Determine rates
  final effectiveCandyRate = candyRate ?? (quintalRate != null ? quintalToCandyRate(quintalRate) : 0);
  final effectiveQuintalRate = quintalRate ?? (candyRate != null ? candyToQuintalRate(candyRate) : 0);

  // Determine quantity
  double qty = manualQuantityQtl ?? balesToQuintals(bales, baleWeight: baleWeight);

  // Apply deductions
  if (moistureDeduction > 0) {
    qty = applyMoistureDeduction(qty, moistureDeduction);
  }
  if (trashDeduction > 0) {
    qty = applyTrashDeduction(qty, trashDeduction);
  }

  // Calculate gross amount
  final grossAmount = qty * effectiveQuintalRate;

  return CottonCalculation(
    quintalRate: effectiveQuintalRate,
    candyRate: effectiveCandyRate,
    bales: bales,
    quantityQtl: qty,
    quantityKg: quintalsToKg(qty),
    grossAmount: grossAmount,
  );
}
