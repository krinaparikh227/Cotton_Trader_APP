/// Payment repository — data access for payments.
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../main.dart';

/// Provider for all payments.
final paymentsProvider = FutureProvider<List<Payment>>((ref) async {
  final db = ref.watch(databaseProvider);
  return db.getAllPayments();
});

/// Provider for payments by invoice.
final paymentsByInvoiceProvider = FutureProvider.family<List<Payment>, String>((ref, invoiceId) async {
  final db = ref.watch(databaseProvider);
  return db.getPaymentsByInvoice(invoiceId);
});

/// Provider for payments by party.
final paymentsByPartyProvider = FutureProvider.family<List<Payment>, String>((ref, partyId) async {
  final db = ref.watch(databaseProvider);
  return db.getPaymentsByParty(partyId);
});

/// Payment repository.
class PaymentRepository {
  final AppDatabase _db;

  PaymentRepository(this._db);

  Future<void> recordPayment({
    required String id,
    required String invoiceId,
    required String partyId,
    required double amount,
    required DateTime paymentDate,
    required String paymentMode,
    String? referenceNo,
    String? notes,
  }) async {
    await _db.recordPayment(PaymentsCompanion(
      id: Value(id),
      invoiceId: Value(invoiceId),
      partyId: Value(partyId),
      amount: Value(amount),
      paymentDate: Value(paymentDate),
      paymentMode: Value(paymentMode),
      referenceNo: Value(referenceNo),
      notes: Value(notes),
    ));
  }
}

final paymentRepositoryProvider = Provider<PaymentRepository>((ref) {
  return PaymentRepository(ref.watch(databaseProvider));
});
