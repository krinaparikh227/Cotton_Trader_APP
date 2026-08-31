/// Currency formatting utilities for Indian Rupee.
///
/// Provides ₹ formatting with Indian number grouping (lakhs/crores)
/// and amount-in-words conversion (mandatory for GST invoices).
library;

/// Formats a number as Indian currency.
///
/// Example: 2429568.00 → "₹24,29,568.00"
String formatCurrency(double amount) {
  final isNegative = amount < 0;
  final absAmount = amount.abs();

  // Split into integer and decimal parts
  final parts = absAmount.toStringAsFixed(2).split('.');
  final intPart = parts[0];
  final decPart = parts[1];

  // Apply Indian grouping: last 3, then groups of 2
  final formatted = _indianGrouping(intPart);

  return '${isNegative ? "-" : ""}₹$formatted.$decPart';
}

/// Formats a number as Indian currency without decimal places.
///
/// Example: 2429568 → "₹24,29,568"
String formatCurrencyNoDecimal(double amount) {
  final isNegative = amount < 0;
  final absAmount = amount.abs();
  final intPart = absAmount.round().toString();
  final formatted = _indianGrouping(intPart);
  return '${isNegative ? "-" : ""}₹$formatted';
}

/// Formats a number with Indian grouping (no ₹ symbol).
///
/// Example: 2429568 → "24,29,568"
String formatIndianNumber(double amount) {
  final parts = amount.toStringAsFixed(2).split('.');
  return '${_indianGrouping(parts[0])}.${parts[1]}';
}

/// Applies Indian number grouping.
///
/// Last 3 digits, then groups of 2.
/// 2429568 → 24,29,568
String _indianGrouping(String number) {
  if (number.length <= 3) return number;

  final last3 = number.substring(number.length - 3);
  var remaining = number.substring(0, number.length - 3);

  final buffer = StringBuffer();
  while (remaining.length > 2) {
    buffer.write('${remaining.substring(remaining.length - 2)},');
    remaining = remaining.substring(0, remaining.length - 2);
  }
  if (remaining.isNotEmpty) {
    buffer.write('$remaining,');
  }

  // Reverse the groups
  final groups = buffer.toString().split(',').reversed.where((s) => s.isNotEmpty);
  return '${groups.join(",")},${last3}';
}

// ─── Amount in Words (Indian System) ──────────────────────────────────

const _ones = [
  '', 'One', 'Two', 'Three', 'Four', 'Five', 'Six', 'Seven', 'Eight', 'Nine',
  'Ten', 'Eleven', 'Twelve', 'Thirteen', 'Fourteen', 'Fifteen', 'Sixteen',
  'Seventeen', 'Eighteen', 'Nineteen',
];

const _tens = [
  '', '', 'Twenty', 'Thirty', 'Forty', 'Fifty', 'Sixty', 'Seventy', 'Eighty',
  'Ninety',
];

/// Converts a number to words in Indian format.
///
/// Example: 2551046 → "Twenty Five Lakh Fifty One Thousand Forty Six Rupees Only"
///
/// Supports up to ₹99,99,99,99,999 (99 Arab).
String amountInWords(double amount) {
  if (amount == 0) return 'Zero Rupees Only';

  final isNegative = amount < 0;
  final absAmount = amount.abs();

  // Split into rupees and paise
  final rupees = absAmount.truncate();
  final paise = ((absAmount - rupees) * 100).round();

  final parts = <String>[];

  if (isNegative) parts.add('Minus');

  if (rupees > 0) {
    parts.add(_convertToIndianWords(rupees));
    parts.add(rupees == 1 ? 'Rupee' : 'Rupees');
  }

  if (paise > 0) {
    if (rupees > 0) parts.add('and');
    parts.add(_convertToIndianWords(paise));
    parts.add(paise == 1 ? 'Paisa' : 'Paise');
  }

  if (rupees == 0 && paise == 0) {
    parts.add('Zero Rupees');
  }

  parts.add('Only');

  return parts.join(' ');
}

String _convertToIndianWords(int number) {
  if (number == 0) return '';
  if (number < 0) return _convertToIndianWords(-number);

  final parts = <String>[];

  // Crore (1,00,00,000)
  if (number >= 10000000) {
    parts.add(_convertToIndianWords(number ~/ 10000000));
    parts.add('Crore');
    number %= 10000000;
  }

  // Lakh (1,00,000)
  if (number >= 100000) {
    parts.add(_convertToIndianWords(number ~/ 100000));
    parts.add('Lakh');
    number %= 100000;
  }

  // Thousand (1,000)
  if (number >= 1000) {
    parts.add(_convertToIndianWords(number ~/ 1000));
    parts.add('Thousand');
    number %= 1000;
  }

  // Hundred (100)
  if (number >= 100) {
    parts.add(_ones[number ~/ 100]);
    parts.add('Hundred');
    number %= 100;
  }

  // Ones and Tens
  if (number > 0) {
    if (number < 20) {
      parts.add(_ones[number]);
    } else {
      parts.add(_tens[number ~/ 10]);
      if (number % 10 > 0) {
        parts.add(_ones[number % 10]);
      }
    }
  }

  return parts.join(' ');
}
