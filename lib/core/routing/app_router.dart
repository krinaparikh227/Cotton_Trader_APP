/// App routing configuration using GoRouter.
///
/// Defines bottom navigation shell and all page routes.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../features/bills/presentation/bill_list_screen.dart';
import '../../features/bills/presentation/bill_form_screen.dart';
import '../../features/bills/presentation/bill_detail_screen.dart';
import '../../features/parties/presentation/party_list_screen.dart';
import '../../features/parties/presentation/party_form_screen.dart';
import '../../features/parties/presentation/party_detail_screen.dart';
import '../../features/payments/presentation/payment_list_screen.dart';
import '../../features/payments/presentation/payment_form_screen.dart';
import '../../features/ledger/presentation/party_ledger_screen.dart';
import '../../features/reports/presentation/reports_screen.dart';
import '../../features/reports/presentation/gst_report_screen.dart';

/// Navigation shell key for maintaining state across tabs.
final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

/// The app router configuration.
final GoRouter appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/dashboard',
  routes: [
    // ─── Bottom Navigation Shell ──────────────────────────────────
    ShellRoute(
      navigatorKey: _shellNavigatorKey,
      builder: (context, state, child) => AppShell(child: child),
      routes: [
        GoRoute(
          path: '/dashboard',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: DashboardScreen(),
          ),
        ),
        GoRoute(
          path: '/bills',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: BillListScreen(),
          ),
        ),
        GoRoute(
          path: '/parties',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: PartyListScreen(),
          ),
        ),
        GoRoute(
          path: '/reports',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: ReportsScreen(),
          ),
        ),
      ],
    ),

    // ─── Full-screen Routes (outside bottom nav) ──────────────────

    // Bill routes
    GoRoute(
      path: '/bills/new/:type',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => BillFormScreen(
        invoiceType: state.pathParameters['type'] ?? 'sale',
      ),
    ),
    GoRoute(
      path: '/bills/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => BillDetailScreen(
        invoiceId: state.pathParameters['id']!,
      ),
    ),
    GoRoute(
      path: '/bills/:id/edit',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => BillFormScreen(
        invoiceType: 'sale', // Will be determined by existing bill
        editInvoiceId: state.pathParameters['id'],
      ),
    ),

    // Party routes
    GoRoute(
      path: '/parties/new',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const PartyFormScreen(),
    ),
    GoRoute(
      path: '/parties/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => PartyDetailScreen(
        partyId: state.pathParameters['id']!,
      ),
    ),
    GoRoute(
      path: '/parties/:id/edit',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => PartyFormScreen(
        editPartyId: state.pathParameters['id'],
      ),
    ),
    GoRoute(
      path: '/parties/:id/ledger',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => PartyLedgerScreen(
        partyId: state.pathParameters['id']!,
      ),
    ),

    // Payment routes
    GoRoute(
      path: '/payments',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const PaymentListScreen(),
    ),
    GoRoute(
      path: '/payments/new',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) {
        final invoiceId = state.uri.queryParameters['invoiceId'];
        final partyId = state.uri.queryParameters['partyId'];
        return PaymentFormScreen(
          invoiceId: invoiceId,
          partyId: partyId,
        );
      },
    ),

    // GST Report
    GoRoute(
      path: '/reports/gst',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const GstReportScreen(),
    ),
  ],
);

/// App shell with bottom navigation bar.
class AppShell extends StatelessWidget {
  final Widget child;

  const AppShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _calculateSelectedIndex(context),
        onDestinationSelected: (index) => _onItemTapped(index, context),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Bills',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'Parties',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Reports',
          ),
        ],
      ),
      floatingActionButton: _buildFab(context),
    );
  }

  Widget _buildFab(BuildContext context) {
    return FloatingActionButton(
      onPressed: () => _showQuickActions(context),
      child: const Icon(Icons.add),
    );
  }

  void _showQuickActions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Quick Actions',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _quickAction(
                  context,
                  icon: Icons.arrow_upward,
                  label: 'Sale',
                  color: Colors.green,
                  onTap: () {
                    Navigator.pop(ctx);
                    context.push('/bills/new/sale');
                  },
                ),
                _quickAction(
                  context,
                  icon: Icons.arrow_downward,
                  label: 'Purchase',
                  color: Colors.red,
                  onTap: () {
                    Navigator.pop(ctx);
                    context.push('/bills/new/purchase');
                  },
                ),
                _quickAction(
                  context,
                  icon: Icons.payments,
                  label: 'Payment',
                  color: Colors.blue,
                  onTap: () {
                    Navigator.pop(ctx);
                    context.push('/payments/new');
                  },
                ),
                _quickAction(
                  context,
                  icon: Icons.person_add,
                  label: 'Party',
                  color: Colors.orange,
                  onTap: () {
                    Navigator.pop(ctx);
                    context.push('/parties/new');
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _quickAction(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 8),
          Text(label, style: Theme.of(context).textTheme.labelMedium),
        ],
      ),
    );
  }

  int _calculateSelectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    if (location.startsWith('/dashboard')) return 0;
    if (location.startsWith('/bills')) return 1;
    if (location.startsWith('/parties')) return 2;
    if (location.startsWith('/reports')) return 3;
    return 0;
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.go('/dashboard');
      case 1:
        context.go('/bills');
      case 2:
        context.go('/parties');
      case 3:
        context.go('/reports');
    }
  }
}
