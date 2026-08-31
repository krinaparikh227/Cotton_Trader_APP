/// Dashboard screen — the main home screen of Cotton Trader.
///
/// Shows business overview, stats cards, quick actions,
/// sales chart, and recent transactions.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/theme/color_scheme.dart';
import '../data/dashboard_repository.dart';
import 'widgets/stats_card.dart';
import 'widgets/quick_actions.dart';
import 'widgets/recent_transactions.dart';
import 'widgets/sales_chart.dart';

/// The main dashboard / home screen.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(dashboardStatsProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(dashboardStatsProvider);
          ref.invalidate(recentInvoicesProvider);
        },
        child: CustomScrollView(
          slivers: [
            // ─── App Bar ──────────────────────────────────────────
            SliverAppBar(
              expandedHeight: 120,
              floating: false,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                titlePadding: const EdgeInsets.only(left: 16, bottom: 16),
                title: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${greeting()} 👋',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colorScheme.onSurface.withValues(alpha: 0.7),
                      ),
                    ),
                    Text(
                      'Cotton Trader',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.notifications_outlined),
                  onPressed: () {
                    // TODO: Notifications (Phase 2)
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.settings_outlined),
                  onPressed: () {
                    // TODO: Settings screen
                  },
                ),
                const SizedBox(width: 8),
              ],
            ),

            // ─── Stats Cards ──────────────────────────────────────
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              sliver: SliverToBoxAdapter(
                child: statsAsync.when(
                  data: (stats) => Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: StatsCard(
                              title: "Today's Sales",
                              value: formatCurrencyNoDecimal(stats.todaySales),
                              icon: Icons.arrow_upward,
                              color: AppColors.profit,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: StatsCard(
                              title: "Today's Purchase",
                              value: formatCurrencyNoDecimal(stats.todayPurchases),
                              icon: Icons.arrow_downward,
                              color: AppColors.loss,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: StatsCard(
                              title: 'Receivable',
                              value: formatCurrencyNoDecimal(stats.totalReceivable),
                              icon: Icons.account_balance_wallet,
                              color: Colors.blue,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: StatsCard(
                              title: 'Payable',
                              value: formatCurrencyNoDecimal(stats.totalPayable),
                              icon: Icons.payment,
                              color: Colors.orange,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  loading: () => const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: CircularProgressIndicator(),
                    ),
                  ),
                  error: (e, _) => Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Text('Error loading stats: $e'),
                    ),
                  ),
                ),
              ),
            ),

            // ─── Quick Actions ────────────────────────────────────
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
              sliver: SliverToBoxAdapter(
                child: QuickActionsWidget(
                  onSale: () => context.push('/bills/new/sale'),
                  onPurchase: () => context.push('/bills/new/purchase'),
                  onPayment: () => context.push('/payments/new'),
                  onParty: () => context.push('/parties/new'),
                ),
              ),
            ),

            // ─── Sales Chart ──────────────────────────────────────
            const SliverPadding(
              padding: EdgeInsets.fromLTRB(16, 20, 16, 0),
              sliver: SliverToBoxAdapter(
                child: SalesChartWidget(),
              ),
            ),

            // ─── Recent Transactions ──────────────────────────────
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
              sliver: SliverToBoxAdapter(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Recent Transactions',
                      style: theme.textTheme.titleMedium,
                    ),
                    TextButton(
                      onPressed: () => context.go('/bills'),
                      child: const Text('View All'),
                    ),
                  ],
                ),
              ),
            ),

            const SliverPadding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 100),
              sliver: RecentTransactionsWidget(),
            ),
          ],
        ),
      ),
    );
  }
}
