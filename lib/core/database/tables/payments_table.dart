/// Payments table definition for Drift.
import 'package:drift/drift.dart';

/// Stores payment records against invoices.
///
/// Tracks how much has been paid, when, and by what mode.
/// Multiple payments can be recorded per invoice (partial payments).
@DataClassName('Payment')
class Payments extends Table {
  /// Unique ID (UUID).
  TextColumn get id => text()();

  /// Invoice ID this payment is against (FK → invoices.id).
  TextColumn get invoiceId => text()();

  /// Party ID for easy lookup (FK → parties.id).
  TextColumn get partyId => text()();

  /// Payment amount (₹).
  RealColumn get amount => real()();

  /// Date of payment.
  DateTimeColumn get paymentDate => dateTime()();

  /// Payment mode: cash, upi, bank_transfer, cheque, neft, rtgs.
  TextColumn get paymentMode => text().withDefault(const Constant('cash'))();

  /// Reference number (UTR, cheque no, etc.).
  TextColumn get referenceNo => text().nullable()();

  /// Notes/remarks.
  TextColumn get notes => text().nullable()();

  /// Timestamp when created.
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
