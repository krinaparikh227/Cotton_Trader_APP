/// Invoice line items table definition for Drift.
import 'package:drift/drift.dart';

/// Stores individual line items within an invoice.
///
/// Each invoice can have multiple items (e.g., different cotton commodities).
/// Contains cotton-specific fields like bales, HSN code.
@DataClassName('InvoiceItem')
class InvoiceItems extends Table {
  /// Unique ID (UUID).
  TextColumn get id => text()();

  /// Parent invoice ID (FK → invoices.id).
  TextColumn get invoiceId => text()();

  /// Commodity name (e.g., "Raw Cotton / Cotton Bales").
  TextColumn get commodity => text()();

  /// HSN code (e.g., "5201").
  TextColumn get hsnCode => text()();

  /// Number of bales (cotton-specific).
  IntColumn get bales => integer().withDefault(const Constant(0))();

  /// Quantity in quintals/kg.
  RealColumn get quantity => real().withDefault(const Constant(0.0))();

  /// Unit of measurement (Qtl, Kg, etc.).
  TextColumn get unit => text().withDefault(const Constant('Qtl'))();

  /// Rate per unit (₹).
  RealColumn get rate => real().withDefault(const Constant(0.0))();

  /// Line item amount: quantity × rate (₹).
  RealColumn get amount => real().withDefault(const Constant(0.0))();

  /// Candy rate used for conversion (if applicable).
  RealColumn get candyRate => real().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
