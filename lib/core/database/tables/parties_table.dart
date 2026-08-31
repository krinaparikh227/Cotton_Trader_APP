/// Party (customer/supplier) table definition for Drift.
import 'package:drift/drift.dart';

/// Stores party/customer/supplier information.
///
/// Used for:
/// - Party master list
/// - Invoice party selection
/// - Ledger generation
/// - GST intra/inter-state detection (via state code)
@DataClassName('Party')
class Parties extends Table {
  /// Unique ID (UUID).
  TextColumn get id => text()();

  /// Party/mill name.
  TextColumn get name => text().withLength(min: 1, max: 200)();

  /// 15-character GSTIN (optional).
  TextColumn get gstin => text().nullable()();

  /// Phone/WhatsApp number.
  TextColumn get phone => text().nullable()();

  /// Email address.
  TextColumn get email => text().nullable()();

  /// Party type: buyer, seller, both.
  TextColumn get partyType => text().withDefault(const Constant('both'))();

  /// Full address.
  TextColumn get address => text().nullable()();

  /// 2-digit state code (extracted from GSTIN or manual).
  TextColumn get stateCode => text().withLength(min: 2, max: 2).nullable()();

  /// City.
  TextColumn get city => text().nullable()();

  /// Opening balance (positive = receivable, negative = payable).
  RealColumn get openingBalance => real().withDefault(const Constant(0.0))();

  /// Whether this party is active.
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();

  /// Timestamp when created.
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  /// Timestamp when last updated.
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
