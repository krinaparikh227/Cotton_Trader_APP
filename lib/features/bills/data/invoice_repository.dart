/// Invoice repository — data access for bills.
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../main.dart';

/// Provider for all invoices.
final invoicesProvider = FutureProvider<List<Invoice>>((ref) async {
  final db = ref.watch(databaseProvider);
  return db.getAllInvoices();
});

/// Provider for invoices filtered by type.
final invoicesByTypeProvider = FutureProvider.family<List<Invoice>, String>((ref, type) async {
  final db = ref.watch(databaseProvider);
  return db.getInvoicesByType(type);
});

/// Provider for invoices of a specific party.
final invoicesByPartyProvider = FutureProvider.family<List<Invoice>, String>((ref, partyId) async {
  final db = ref.watch(databaseProvider);
  return db.getInvoicesByParty(partyId);
});

/// Provider for a single invoice by ID.
final invoiceByIdProvider = FutureProvider.family<Invoice?, String>((ref, id) async {
  final db = ref.watch(databaseProvider);
  return db.getInvoiceById(id);
});

/// Provider for invoice items.
final invoiceItemsProvider = FutureProvider.family<List<InvoiceItem>, String>((ref, invoiceId) async {
  final db = ref.watch(databaseProvider);
  return db.getInvoiceItems(invoiceId);
});

/// Provider for the next invoice number.
final nextInvoiceNumberProvider = FutureProvider.family<String, String>((ref, type) async {
  final db = ref.watch(databaseProvider);
  return db.getNextInvoiceNumber(type);
});

/// Invoice repository for CRUD operations.
class InvoiceRepository {
  final AppDatabase _db;

  InvoiceRepository(this._db);

  /// Creates a new invoice with line items.
  Future<void> createInvoice({
    required String id,
    required String invoiceNo,
    required String invoiceType,
    required DateTime invoiceDate,
    required String partyId,
    required double taxableAmount,
    required double cgstRate,
    required double cgstAmount,
    required double sgstRate,
    required double sgstAmount,
    required double igstRate,
    required double igstAmount,
    required double totalAmount,
    String? notes,
    required List<InvoiceItemData> items,
  }) async {
    await _db.transaction(() async {
      // Insert invoice
      await _db.insertInvoice(InvoicesCompanion(
        id: Value(id),
        invoiceNo: Value(invoiceNo),
        invoiceType: Value(invoiceType),
        invoiceDate: Value(invoiceDate),
        partyId: Value(partyId),
        taxableAmount: Value(taxableAmount),
        cgstRate: Value(cgstRate),
        cgstAmount: Value(cgstAmount),
        sgstRate: Value(sgstRate),
        sgstAmount: Value(sgstAmount),
        igstRate: Value(igstRate),
        igstAmount: Value(igstAmount),
        totalAmount: Value(totalAmount),
        notes: Value(notes),
      ));

      // Insert line items
      for (final item in items) {
        await _db.insertInvoiceItem(InvoiceItemsCompanion(
          id: Value(item.id),
          invoiceId: Value(id),
          commodity: Value(item.commodity),
          hsnCode: Value(item.hsnCode),
          bales: Value(item.bales),
          quantity: Value(item.quantity),
          unit: Value(item.unit),
          rate: Value(item.rate),
          amount: Value(item.amount),
          candyRate: Value(item.candyRate),
        ));
      }
    });
  }

  /// Deletes an invoice and all related data.
  Future<void> deleteInvoice(String id) async {
    await _db.deleteInvoice(id);
  }
}

/// Data class for creating invoice items.
class InvoiceItemData {
  final String id;
  final String commodity;
  final String hsnCode;
  final int bales;
  final double quantity;
  final String unit;
  final double rate;
  final double amount;
  final double? candyRate;

  const InvoiceItemData({
    required this.id,
    required this.commodity,
    required this.hsnCode,
    required this.bales,
    required this.quantity,
    required this.unit,
    required this.rate,
    required this.amount,
    this.candyRate,
  });
}

/// Provider for the invoice repository.
final invoiceRepositoryProvider = Provider<InvoiceRepository>((ref) {
  return InvoiceRepository(ref.watch(databaseProvider));
});
