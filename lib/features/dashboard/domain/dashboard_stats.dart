/// Dashboard statistics model.
class DashboardStats {
  final double todaySales;
  final double todayPurchases;
  final double totalReceivable;
  final double totalPayable;
  final int totalBills;
  final double totalTurnover;

  const DashboardStats({
    required this.todaySales,
    required this.todayPurchases,
    required this.totalReceivable,
    required this.totalPayable,
    required this.totalBills,
    required this.totalTurnover,
  });

  static const empty = DashboardStats(
    todaySales: 0,
    todayPurchases: 0,
    totalReceivable: 0,
    totalPayable: 0,
    totalBills: 0,
    totalTurnover: 0,
  );
}
