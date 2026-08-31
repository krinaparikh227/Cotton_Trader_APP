/// Party repository — data access layer for parties.
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../main.dart';

/// Provider for all parties list.
final partiesProvider = FutureProvider<List<Party>>((ref) async {
  final db = ref.watch(databaseProvider);
  return db.getAllParties();
});

/// Provider for a single party by ID.
final partyByIdProvider = FutureProvider.family<Party?, String>((ref, id) async {
  final db = ref.watch(databaseProvider);
  return db.getPartyById(id);
});

/// Provider for searching parties.
final partySearchProvider = FutureProvider.family<List<Party>, String>((ref, query) async {
  final db = ref.watch(databaseProvider);
  if (query.isEmpty) return db.getAllParties();
  return db.searchParties(query);
});

/// Party repository for CRUD operations.
class PartyRepository {
  final AppDatabase _db;

  PartyRepository(this._db);

  Future<void> createParty({
    required String id,
    required String name,
    String? gstin,
    String? phone,
    String? email,
    String partyType = 'both',
    String? address,
    String? stateCode,
    String? city,
    double openingBalance = 0,
  }) async {
    await _db.insertParty(PartiesCompanion(
      id: Value(id),
      name: Value(name),
      gstin: Value(gstin),
      phone: Value(phone),
      email: Value(email),
      partyType: Value(partyType),
      address: Value(address),
      stateCode: Value(stateCode),
      city: Value(city),
      openingBalance: Value(openingBalance),
    ));
  }

  Future<void> updateParty({
    required String id,
    required String name,
    String? gstin,
    String? phone,
    String? email,
    String partyType = 'both',
    String? address,
    String? stateCode,
    String? city,
    double openingBalance = 0,
  }) async {
    await _db.updateParty(PartiesCompanion(
      id: Value(id),
      name: Value(name),
      gstin: Value(gstin),
      phone: Value(phone),
      email: Value(email),
      partyType: Value(partyType),
      address: Value(address),
      stateCode: Value(stateCode),
      city: Value(city),
      openingBalance: Value(openingBalance),
      updatedAt: Value(DateTime.now()),
    ));
  }

  Future<void> deleteParty(String id) async {
    await _db.deleteParty(id);
  }
}

/// Provider for the party repository.
final partyRepositoryProvider = Provider<PartyRepository>((ref) {
  return PartyRepository(ref.watch(databaseProvider));
});
