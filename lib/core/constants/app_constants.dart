/// General application constants.
library;

/// Application metadata.
const String kAppName = 'Cotton Trader';
const String kAppVersion = '1.0.0';

/// Invoice number prefixes.
const String kSaleInvoicePrefix = 'SI';
const String kPurchaseInvoicePrefix = 'PI';

/// Invoice types.
enum InvoiceType {
  sale('Sale'),
  purchase('Purchase');

  final String label;
  const InvoiceType(this.label);
}

/// Payment statuses.
enum PaymentStatus {
  pending('Pending', 'Unpaid'),
  partial('Partial', 'Partially Paid'),
  paid('Paid', 'Fully Paid');

  final String label;
  final String description;
  const PaymentStatus(this.label, this.description);
}

/// Payment modes.
enum PaymentMode {
  cash('Cash'),
  upi('UPI'),
  bankTransfer('Bank Transfer'),
  cheque('Cheque'),
  neft('NEFT'),
  rtgs('RTGS');

  final String label;
  const PaymentMode(this.label);
}

/// Party types.
enum PartyType {
  buyer('Buyer'),
  seller('Seller'),
  both('Buyer & Seller');

  final String label;
  const PartyType(this.label);
}

/// Financial year helper.
/// Returns e.g., "2026" for the current financial year (Apr-Mar).
String currentFinancialYear() {
  final now = DateTime.now();
  final fy = now.month >= 4 ? now.year : now.year - 1;
  return fy.toString();
}
