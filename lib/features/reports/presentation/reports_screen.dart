/// Reports screen — hub for all reports and exports.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Main reports screen with cards linking to specific reports.
class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Reports')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _ReportCard(
            icon: Icons.receipt_long,
            title: 'GST Report',
            subtitle: 'View & export GST data to Excel',
            color: Colors.blue,
            onTap: () => context.push('/reports/gst'),
          ),
          _ReportCard(
            icon: Icons.payments,
            title: 'Payment Report',
            subtitle: 'All payment records with filters',
            color: Colors.green,
            onTap: () => context.push('/payments'),
          ),
          _ReportCard(
            icon: Icons.people,
            title: 'Party Ledger',
            subtitle: 'Select a party to view statement',
            color: Colors.orange,
            onTap: () => context.go('/parties'),
          ),
          _ReportCard(
            icon: Icons.trending_up,
            title: 'Sales Report',
            subtitle: 'Sales summary by period',
            color: Colors.purple,
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Detailed reports coming in Phase 2!')),
              );
            },
          ),
          _ReportCard(
            icon: Icons.trending_down,
            title: 'Purchase Report',
            subtitle: 'Purchase summary by period',
            color: Colors.red,
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Detailed reports coming in Phase 2!')),
              );
            },
          ),
          _ReportCard(
            icon: Icons.account_balance,
            title: 'Outstanding Report',
            subtitle: 'Receivable & payable summary',
            color: Colors.teal,
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Outstanding report coming in Phase 2!')),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _ReportCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 48, height: 48,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        title: Text(title, style: theme.textTheme.titleSmall),
        subtitle: Text(subtitle, style: theme.textTheme.bodySmall),
        trailing: Icon(Icons.chevron_right,
          color: theme.colorScheme.onSurface.withValues(alpha: 0.3)),
      ),
    );
  }
}
