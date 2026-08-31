/// Main Drift database definition for Cotton Trader.
///
/// Includes all tables and provides the central database instance.
/// Uses SQLite for offline-first data persistence.
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import 'tables/businesses_table.dart';
import 'tables/parties_table.dart';
import 'tables/invoices_table.dart';
import 'tables/invoice_items_table.dart';
import 'tables/payments_table.dart';

part 'app_database.g.dart';

/// The main application database.
///
/// All data is stored locally in SQLite via Drift.
/// Tables: businesses, parties, invoices, invoice_items, payments.
@DriftDatabase(tables: [
  Businesses,
  Parties,
  Invoices,
  InvoiceItems,
  Payments,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  /// Database schema version. Increment when tables change.
  @override
  int get schemaVersion => 1;

  // ─── Business Operations ───────────────────────────────────────────

  /// Gets the business profile (assumes single business for MVP).
  Future<Business?> getBusiness() async {
    return (select(businesses)..limit(1)).getSingleOrNull();
  }

  /// Creates or updates the business profile.
  Future<void> upsertBusiness(BusinessesCompanion business) async {
    await into(businesses).insertOnConflictUpdate(business);
  }

  // ─── Party Operations ─────────────────────────────────────────────

  /// Gets all active parties, ordered by name.
  Future<List<Party>> getAllParties() async {
    return (select(parties)
          ..where((p) => p.isActive.equals(true))
          ..orderBy([(p) => OrderingTerm.asc(p.name)]))
        .get();
  }

  /// Gets a single party by ID.
  Future<Party?> getPartyById(String id) async {
    return (select(parties)..where((p) => p.id.equals(id))).getSingleOrNull();
  }

  /// Searches parties by name.
  Future<List<Party>> searchParties(String query) async {
    return (select(parties)
          ..where((p) => p.name.like('%$query%'))
          ..where((p) => p.isActive.equals(true))
          ..orderBy([(p) => OrderingTerm.asc(p.name)]))
        .get();
  }

  /// Creates a new party.
  Future<void> insertParty(PartiesCompanion party) async {
    await into(parties).insert(party);
  }

  /// Updates an existing party.
  Future<void> updateParty(PartiesCompanion party) async {
    await (update(parties)..where((p) => p.id.equals(party.id.value)))
        .write(party);
  }

  /// Soft-deletes a party (sets isActive to false).
  Future<void> deleteParty(String id) async {
    await (update(parties)..where((p) => p.id.equals(id)))
        .write(const PartiesCompanion(isActive: Value(false)));
  }

  // ─── Invoice Operations ───────────────────────────────────────────

  /// Gets all invoices, newest first.
  Future<List<Invoice>> getAllInvoices() async {
    return (select(invoices)
          ..orderBy([(i) => OrderingTerm.desc(i.invoiceDate)]))
        .get();
  }

  /// Gets invoices filtered by type (sale/purchase).
  Future<List<Invoice>> getInvoicesByType(String type) async {
    return (select(invoices)
          ..where((i) => i.invoiceType.equals(type))
          ..orderBy([(i) => OrderingTerm.desc(i.invoiceDate)]))
        .get();
  }

  /// Gets invoices for a specific party.
  Future<List<Invoice>> getInvoicesByParty(String partyId) async {
    return (select(invoices)
          ..where((i) => i.partyId.equals(partyId))
          ..orderBy([(i) => OrderingTerm.desc(i.invoiceDate)]))
        .get();
  }

  /// Gets a single invoice by ID.
  Future<Invoice?> getInvoiceById(String id) async {
    return (select(invoices)..where((i) => i.id.equals(id))).getSingleOrNull();
  }

  /// Creates a new invoice.
  Future<void> insertInvoice(InvoicesCompanion invoice) async {
    await into(invoices).insert(invoice);
  }

  /// Updates an existing invoice.
  Future<void> updateInvoice(InvoicesCompanion invoice) async {
    await (update(invoices)..where((i) => i.id.equals(invoice.id.value)))
        .write(invoice);
  }

  /// Deletes an invoice and its line items.
  Future<void> deleteInvoice(String id) async {
    await transaction(() async {
      await (delete(invoiceItems)..where((ii) => ii.invoiceId.equals(id))).go();
      await (delete(payments)..where((p) => p.invoiceId.equals(id))).go();
      await (delete(invoices)..where((i) => i.id.equals(id))).go();
    });
  }

  /// Gets the next invoice number for a given type.
  ///
  /// Format: "SI/2026/001" for sales, "PI/2026/001" for purchases.
  Future<String> getNextInvoiceNumber(String type) async {
    final prefix = type == 'sale' ? 'SI' : 'PI';
    final year = DateTime.now().year;

    final count = await (selectOnly(invoices)
          ..addColumns([invoices.id.count()])
          ..where(invoices.invoiceType.equals(type))
          ..where(invoices.invoiceNo.like('$prefix/$year/%')))
        .map((row) => row.read(invoices.id.count()))
        .getSingle();

    final nextNum = (count ?? 0) + 1;
    return '$prefix/$year/${nextNum.toString().padLeft(3, '0')}';
  }

  // ─── Invoice Items Operations ─────────────────────────────────────

  /// Gets all items for an invoice.
  Future<List<InvoiceItem>> getInvoiceItems(String invoiceId) async {
    return (select(invoiceItems)
          ..where((ii) => ii.invoiceId.equals(invoiceId)))
        .get();
  }

  /// Inserts a line item for an invoice.
  Future<void> insertInvoiceItem(InvoiceItemsCompanion item) async {
    await into(invoiceItems).insert(item);
  }

  /// Deletes all items for an invoice.
  Future<void> deleteInvoiceItems(String invoiceId) async {
    await (delete(invoiceItems)..where((ii) => ii.invoiceId.equals(invoiceId)))
        .go();
  }

  // ─── Payment Operations ───────────────────────────────────────────

  /// Gets all payments, newest first.
  Future<List<Payment>> getAllPayments() async {
    return (select(payments)
          ..orderBy([(p) => OrderingTerm.desc(p.paymentDate)]))
        .get();
  }

  /// Gets payments for a specific invoice.
  Future<List<Payment>> getPaymentsByInvoice(String invoiceId) async {
    return (select(payments)
          ..where((p) => p.invoiceId.equals(invoiceId))
          ..orderBy([(p) => OrderingTerm.desc(p.paymentDate)]))
        .get();
  }

  /// Gets payments for a specific party.
  Future<List<Payment>> getPaymentsByParty(String partyId) async {
    return (select(payments)
          ..where((p) => p.partyId.equals(partyId))
          ..orderBy([(p) => OrderingTerm.desc(p.paymentDate)]))
        .get();
  }

  /// Records a payment against an invoice.
  ///
  /// Also updates the invoice's amountPaid and paymentStatus.
  Future<void> recordPayment(PaymentsCompanion payment) async {
    await transaction(() async {
      // Insert payment record
      await into(payments).insert(payment);

      // Update invoice payment status
      final invoice = await getInvoiceById(payment.invoiceId.value);
      if (invoice != null) {
        final newAmountPaid = invoice.amountPaid + payment.amount.value;
        String newStatus;
        if (newAmountPaid >= invoice.totalAmount) {
          newStatus = 'paid';
        } else if (newAmountPaid > 0) {
          newStatus = 'partial';
        } else {
          newStatus = 'pending';
        }

        await (update(invoices)..where((i) => i.id.equals(invoice.id))).write(
          InvoicesCompanion(
            amountPaid: Value(newAmountPaid),
            paymentStatus: Value(newStatus),
            updatedAt: Value(DateTime.now()),
          ),
        );
      }
    });
  }

  // ─── Dashboard / Stats ────────────────────────────────────────────

  /// Gets total sales amount for today.
  Future<double> getTodaySales() async {
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final result = await (selectOnly(invoices)
          ..addColumns([invoices.totalAmount.sum()])
          ..where(invoices.invoiceType.equals('sale'))
          ..where(invoices.invoiceDate.isBiggerOrEqualValue(startOfDay))
          ..where(invoices.invoiceDate.isSmallerThanValue(endOfDay)))
        .map((row) => row.read(invoices.totalAmount.sum()))
        .getSingle();

    return result ?? 0;
  }

  /// Gets total purchase amount for today.
  Future<double> getTodayPurchases() async {
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final result = await (selectOnly(invoices)
          ..addColumns([invoices.totalAmount.sum()])
          ..where(invoices.invoiceType.equals('purchase'))
          ..where(invoices.invoiceDate.isBiggerOrEqualValue(startOfDay))
          ..where(invoices.invoiceDate.isSmallerThanValue(endOfDay)))
        .map((row) => row.read(invoices.totalAmount.sum()))
        .getSingle();

    return result ?? 0;
  }

  /// Gets total outstanding receivable (unpaid sales).
  Future<double> getTotalReceivable() async {
    final result = await (selectOnly(invoices)
          ..addColumns([
            invoices.totalAmount.sum(),
            invoices.amountPaid.sum(),
          ])
          ..where(invoices.invoiceType.equals('sale'))
          ..where(invoices.paymentStatus.isNotIn(['paid'])))
        .map((row) {
      final total = row.read(invoices.totalAmount.sum()) ?? 0;
      final paid = row.read(invoices.amountPaid.sum()) ?? 0;
      return total - paid;
    }).getSingle();

    return result;
  }

  /// Gets total outstanding payable (unpaid purchases).
  Future<double> getTotalPayable() async {
    final result = await (selectOnly(invoices)
          ..addColumns([
            invoices.totalAmount.sum(),
            invoices.amountPaid.sum(),
          ])
          ..where(invoices.invoiceType.equals('purchase'))
          ..where(invoices.paymentStatus.isNotIn(['paid'])))
        .map((row) {
      final total = row.read(invoices.totalAmount.sum()) ?? 0;
      final paid = row.read(invoices.amountPaid.sum()) ?? 0;
      return total - paid;
    }).getSingle();

    return result;
  }

  /// Gets invoice count.
  Future<int> getInvoiceCount() async {
    final result = await (selectOnly(invoices)
          ..addColumns([invoices.id.count()]))
        .map((row) => row.read(invoices.id.count()))
        .getSingle();
    return result ?? 0;
  }

  /// Gets total turnover (all sales).
  Future<double> getTotalTurnover() async {
    final result = await (selectOnly(invoices)
          ..addColumns([invoices.totalAmount.sum()])
          ..where(invoices.invoiceType.equals('sale')))
        .map((row) => row.read(invoices.totalAmount.sum()))
        .getSingle();
    return result ?? 0;
  }
}

/// Opens the SQLite database connection.
LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'cotton_trader.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
