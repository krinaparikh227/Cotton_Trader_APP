/// Business profile table definition for Drift.
import 'package:drift/drift.dart';

/// Stores business profile information.
///
/// This is the trader's own business details, used in:
/// - Invoice headers
/// - GST intra/inter-state detection
/// - PDF generation
@DataClassName('Business')
class Businesses extends Table {
  /// Unique ID (UUID).
  TextColumn get id => text()();

  /// Business name (e.g., "Satyanarayan Industries").
  TextColumn get name => text().withLength(min: 1, max: 200)();

  /// 15-character GSTIN.
  TextColumn get gstin => text().withLength(min: 15, max: 15).nullable()();

  /// Full address.
  TextColumn get address => text().nullable()();

  /// Phone number.
  TextColumn get phone => text().nullable()();

  /// Email address.
  TextColumn get email => text().nullable()();

  /// 2-digit state code (for GST type detection).
  TextColumn get stateCode => text().withLength(min: 2, max: 2).nullable()();

  /// Path to business logo image.
  TextColumn get logoPath => text().nullable()();

  /// Timestamp when created.
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  /// Timestamp when last updated.
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
