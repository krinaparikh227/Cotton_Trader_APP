/// Dashboard repository — fetches stats from database.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../main.dart';
import '../domain/dashboard_stats.dart';

/// Provider for dashboard statistics.
final dashboardStatsProvider = FutureProvider<DashboardStats>((ref) async {
  final db = ref.watch(databaseProvider);
  
  final results = await Future.wait([
    db.getTodaySales(),
    db.getTodayPurchases(),
    db.getTotalReceivable(),
    db.getTotalPayable(),
    db.getInvoiceCount(),
    db.getTotalTurnover(),
  ]);

  return DashboardStats(
    todaySales: results[0] as double,
    todayPurchases: results[1] as double,
    totalReceivable: results[2] as double,
    totalPayable: results[3] as double,
    totalBills: results[4] as int,
    totalTurnover: results[5] as double,
  );
});

/// Provider for recent invoices (last 10).
final recentInvoicesProvider = FutureProvider<List<Invoice>>((ref) async {
  final db = ref.watch(databaseProvider);
  final invoices = await db.getAllInvoices();
  return invoices.take(10).toList();
});
