/// GST calculation engine for Indian taxation.
///
/// Handles intra-state (CGST+SGST), inter-state (IGST),
/// and exempt GST calculations.
library;

import '../constants/gst_constants.dart';

/// Result of a GST calculation.
class GstCalculation {
  /// Type of GST applied.
  final GstType gstType;

  /// Total GST rate (%).
  final double gstRate;

  /// Taxable amount (before GST).
  final double taxableAmount;

  /// CGST rate (%) — only for intra-state.
  final double cgstRate;

  /// CGST amount (₹) — only for intra-state.
  final double cgstAmount;

  /// SGST rate (%) — only for intra-state.
  final double sgstRate;

  /// SGST amount (₹) — only for intra-state.
  final double sgstAmount;

  /// IGST rate (%) — only for inter-state.
  final double igstRate;

  /// IGST amount (₹) — only for inter-state.
  final double igstAmount;

  /// Total GST amount (₹).
  final double totalGstAmount;

  /// Total invoice amount including GST (₹).
  final double totalAmount;

  const GstCalculation({
    required this.gstType,
    required this.gstRate,
    required this.taxableAmount,
    required this.cgstRate,
    required this.cgstAmount,
    required this.sgstRate,
    required this.sgstAmount,
    required this.igstRate,
    required this.igstAmount,
    required this.totalGstAmount,
    required this.totalAmount,
  });
}

/// Determines the GST type based on business and party state codes.
///
/// - Same state → Intra-state (CGST + SGST)
/// - Different state → Inter-state (IGST)
/// - 0% rate → Exempt
GstType determineGstType({
  required String? businessStateCode,
  required String? partyStateCode,
  required double gstRate,
}) {
  if (gstRate == 0) return GstType.exempt;
  if (businessStateCode == null || partyStateCode == null) {
    return GstType.intraState; // Default if state info missing
  }
  return businessStateCode == partyStateCode
      ? GstType.intraState
      : GstType.interState;
}

/// Calculates GST for a given taxable amount.
///
/// [taxableAmount] — the amount before tax.
/// [gstRate] — the total GST rate (e.g., 5.0 for 5%).
/// [businessStateCode] — the 2-digit state code of the business.
/// [partyStateCode] — the 2-digit state code of the party.
GstCalculation calculateGst({
  required double taxableAmount,
  required double gstRate,
  required String? businessStateCode,
  required String? partyStateCode,
}) {
  final gstType = determineGstType(
    businessStateCode: businessStateCode,
    partyStateCode: partyStateCode,
    gstRate: gstRate,
  );

  double cgstRate = 0;
  double cgstAmount = 0;
  double sgstRate = 0;
  double sgstAmount = 0;
  double igstRate = 0;
  double igstAmount = 0;

  switch (gstType) {
    case GstType.intraState:
      // Split GST equally: CGST + SGST
      cgstRate = gstRate / 2;
      sgstRate = gstRate / 2;
      cgstAmount = _roundToTwo(taxableAmount * cgstRate / 100);
      sgstAmount = _roundToTwo(taxableAmount * sgstRate / 100);
      break;

    case GstType.interState:
      // Full rate as IGST
      igstRate = gstRate;
      igstAmount = _roundToTwo(taxableAmount * igstRate / 100);
      break;

    case GstType.exempt:
      // No GST
      break;
  }

  final totalGstAmount = cgstAmount + sgstAmount + igstAmount;
  final totalAmount = _roundToTwo(taxableAmount + totalGstAmount);

  return GstCalculation(
    gstType: gstType,
    gstRate: gstRate,
    taxableAmount: taxableAmount,
    cgstRate: cgstRate,
    cgstAmount: cgstAmount,
    sgstRate: sgstRate,
    sgstAmount: sgstAmount,
    igstRate: igstRate,
    igstAmount: igstAmount,
    totalGstAmount: totalGstAmount,
    totalAmount: totalAmount,
  );
}

/// Rounds a double to 2 decimal places.
double _roundToTwo(double value) {
  return (value * 100).roundToDouble() / 100;
}
