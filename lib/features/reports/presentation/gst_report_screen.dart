/// GST Report screen — view GST data and export to Excel.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/database/app_database.dart';
import '../../bills/data/invoice_repository.dart';
import '../../exports/services/excel_service.dart';

/// Displays GST summary and allows Excel export.
class GstReportScreen extends ConsumerWidget {
  const GstReportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final invoicesAsync = ref.watch(invoicesProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('GST Report'),
        actions: [
          invoicesAsync.when(
            data: (invoices) => FilledButton.icon(
              onPressed: () async {
                try {
                  await GstExcelService.exportGstData(invoices);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Excel exported successfully!')),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Export error: $e')),
                    );
                  }
                }
              },
              icon: const Icon(Icons.file_download, size: 18),
              label: const Text('Excel'),
            ),
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: invoicesAsync.when(
        data: (invoices) {
          if (invoices.isEmpty) {
            return const Center(child: Text('No invoices to report'));
          }

          // Calculate GST totals
          double totalTaxable = 0;
          double totalCgst = 0;
          double totalSgst = 0;
          double totalIgst = 0;
          double totalAmount = 0;

          for (final inv in invoices) {
            totalTaxable += inv.taxableAmount;
            totalCgst += inv.cgstAmount;
            totalSgst += inv.sgstAmount;
            totalIgst += inv.igstAmount;
            totalAmount += inv.totalAmount;
          }

          return Column(
            children: [
              // Summary cards
              Container(
                padding: const EdgeInsets.all(16),
                color: theme.colorScheme.primaryContainer.withValues(alpha: 0.2),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(child: _SummaryItem('Taxable', formatCurrencyNoDecimal(totalTaxable))),
                        Expanded(child: _SummaryItem('CGST', formatCurrencyNoDecimal(totalCgst))),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(child: _SummaryItem('SGST', formatCurrencyNoDecimal(totalSgst))),
                        Expanded(child: _SummaryItem('IGST', formatCurrencyNoDecimal(totalIgst))),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _SummaryItem('Total', formatCurrencyNoDecimal(totalAmount)),
                  ],
                ),
              ),

              // Invoice table
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columnSpacing: 12,
                    columns: const [
                      DataColumn(label: Text('Invoice')),
                      DataColumn(label: Text('Date')),
                      DataColumn(label: Text('Type')),
                      DataColumn(label: Text('Taxable'), numeric: true),
                      DataColumn(label: Text('CGST'), numeric: true),
                      DataColumn(label: Text('SGST'), numeric: true),
                      DataColumn(label: Text('IGST'), numeric: true),
                      DataColumn(label: Text('Total'), numeric: true),
                    ],
                    rows: invoices.map((inv) => DataRow(
                      cells: [
                        DataCell(Text(inv.invoiceNo, style: theme.textTheme.bodySmall)),
                        DataCell(Text(formatDateShort(inv.invoiceDate), style: theme.textTheme.bodySmall)),
                        DataCell(Text(inv.invoiceType.toUpperCase(), style: theme.textTheme.bodySmall)),
                        DataCell(Text(formatCurrencyNoDecimal(inv.taxableAmount), style: theme.textTheme.bodySmall)),
                        DataCell(Text(formatCurrencyNoDecimal(inv.cgstAmount), style: theme.textTheme.bodySmall)),
                        DataCell(Text(formatCurrencyNoDecimal(inv.sgstAmount), style: theme.textTheme.bodySmall)),
                        DataCell(Text(formatCurrencyNoDecimal(inv.igstAmount), style: theme.textTheme.bodySmall)),
                        DataCell(Text(formatCurrencyNoDecimal(inv.totalAmount),
                          style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold))),
                      ],
                    )).toList(),
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final String label;
  final String value;

  const _SummaryItem(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: Theme.of(context).textTheme.labelSmall),
        Text(value, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
      ],
    );
  }
}
