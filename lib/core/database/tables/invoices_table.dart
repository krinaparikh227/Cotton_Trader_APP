/// Invoice (bill) table definition for Drift.
import 'package:drift/drift.dart';

/// Stores sale/purchase invoices (bills).
///
/// This is the core table — every bill created in the app
/// is stored here with GST breakdown and payment status.
@DataClassName('Invoice')
class Invoices extends Table {
  /// Unique ID (UUID).
  TextColumn get id => text()();

  /// Sequential invoice number (e.g., "SI/2026/001").
  TextColumn get invoiceNo => text().withLength(min: 1, max: 50)();

  /// Invoice type: "sale" or "purchase".
  TextColumn get invoiceType => text()();

  /// Invoice date.
  DateTimeColumn get invoiceDate => dateTime()();

  /// Party ID (FK → parties.id).
  TextColumn get partyId => text()();

  /// Taxable amount before GST (₹).
  RealColumn get taxableAmount => real().withDefault(const Constant(0.0))();

  /// CGST rate (%).
  RealColumn get cgstRate => real().withDefault(const Constant(0.0))();

  /// CGST amount (₹).
  RealColumn get cgstAmount => real().withDefault(const Constant(0.0))();

  /// SGST rate (%).
  RealColumn get sgstRate => real().withDefault(const Constant(0.0))();

  /// SGST amount (₹).
  RealColumn get sgstAmount => real().withDefault(const Constant(0.0))();

  /// IGST rate (%).
  RealColumn get igstRate => real().withDefault(const Constant(0.0))();

  /// IGST amount (₹).
  RealColumn get igstAmount => real().withDefault(const Constant(0.0))();

  /// Total invoice amount including GST (₹).
  RealColumn get totalAmount => real().withDefault(const Constant(0.0))();

  /// Payment status: "pending", "partial", "paid".
  TextColumn get paymentStatus => text().withDefault(const Constant('pending'))();

  /// Total amount paid so far (₹).
  RealColumn get amountPaid => real().withDefault(const Constant(0.0))();

  /// Notes/remarks.
  TextColumn get notes => text().nullable()();

  /// Timestamp when created.
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  /// Timestamp when last updated.
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
