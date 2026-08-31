/// Bill list screen — the bill register showing all invoices.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/theme/color_scheme.dart';
import '../../../core/database/app_database.dart';
import '../data/invoice_repository.dart';

/// Filter state for the bill list.
final _billFilterProvider = StateProvider<String>((ref) => 'all');

/// Bill register screen showing all invoices with filter tabs.
class BillListScreen extends ConsumerWidget {
  const BillListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(_billFilterProvider);
    final invoicesAsync = filter == 'all'
        ? ref.watch(invoicesProvider)
        : ref.watch(invoicesByTypeProvider(filter));
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bill Register'),
        actions: [
          IconButton(
            icon: const Icon(Icons.file_download_outlined),
            tooltip: 'Export GST Excel',
            onPressed: () => context.push('/reports/gst'),
          ),
        ],
      ),
      body: Column(
        children: [
          // ─── Filter Tabs ──────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'all', label: Text('All')),
                ButtonSegment(value: 'sale', label: Text('Sales')),
                ButtonSegment(value: 'purchase', label: Text('Purchases')),
              ],
              selected: {filter},
              onSelectionChanged: (v) {
                ref.read(_billFilterProvider.notifier).state = v.first;
              },
            ),
          ),

          // ─── Invoice List ─────────────────────────────────────
          Expanded(
            child: invoicesAsync.when(
              data: (invoices) {
                if (invoices.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.receipt_long_outlined, size: 64,
                          color: theme.colorScheme.onSurface.withValues(alpha: 0.2)),
                        const SizedBox(height: 16),
                        Text(
                          'No bills yet',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                // Summary bar
                final totalAmount = invoices.fold<double>(0, (sum, i) => sum + i.totalAmount);

                return Column(
                  children: [
                    // Summary
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Column(
                            children: [
                              Text('Bills', style: theme.textTheme.labelSmall),
                              Text('${invoices.length}',
                                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                            ],
                          ),
                          Container(width: 1, height: 30,
                            color: theme.colorScheme.outlineVariant),
                          Column(
                            children: [
                              Text('Total', style: theme.textTheme.labelSmall),
                              Text(formatCurrencyNoDecimal(totalAmount),
                                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // List
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: () async => ref.invalidate(invoicesProvider),
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                          itemCount: invoices.length,
                          itemBuilder: (context, index) {
                            final invoice = invoices[index];
                            return _BillCard(invoice: invoice);
                          },
                        ),
                      ),
                    ),
                  ],
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
            ),
          ),
        ],
      ),
    );
  }
}

class _BillCard extends StatelessWidget {
  final Invoice invoice;

  const _BillCard({required this.invoice});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isSale = invoice.invoiceType == 'sale';

    final statusColor = switch (invoice.paymentStatus) {
      'paid' => AppColors.statusPaidText,
      'partial' => AppColors.statusPartialText,
      _ => AppColors.statusPendingText,
    };
    final statusBg = switch (invoice.paymentStatus) {
      'paid' => AppColors.statusPaid,
      'partial' => AppColors.statusPartial,
      _ => AppColors.statusPending,
    };

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: () => context.push('/bills/${invoice.id}'),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(
                      color: (isSale ? AppColors.profit : AppColors.loss).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      isSale ? Icons.arrow_upward : Icons.arrow_downward,
                      color: isSale ? AppColors.profit : AppColors.loss, size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(invoice.invoiceNo, style: theme.textTheme.titleSmall),
                        Text(formatDate(invoice.invoiceDate),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                          )),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        formatCurrencyNoDecimal(invoice.totalAmount),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: isSale ? AppColors.profit : AppColors.loss,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: statusBg,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          invoice.paymentStatus.toUpperCase(),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: statusColor, fontWeight: FontWeight.w600, fontSize: 10,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
