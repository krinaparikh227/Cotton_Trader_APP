/// Bill detail screen — view full invoice with line items and actions.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/constants/gst_constants.dart';
import '../../../core/theme/color_scheme.dart';
import '../../../core/database/app_database.dart';
import '../../parties/data/party_repository.dart';
import '../data/invoice_repository.dart';
import '../services/pdf_invoice_service.dart';
import 'package:printing/printing.dart';

/// Displays the full details of an invoice.
class BillDetailScreen extends ConsumerWidget {
  final String invoiceId;

  const BillDetailScreen({super.key, required this.invoiceId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final invoiceAsync = ref.watch(invoiceByIdProvider(invoiceId));
    final itemsAsync = ref.watch(invoiceItemsProvider(invoiceId));
    final theme = Theme.of(context);

    return invoiceAsync.when(
      data: (invoice) {
        if (invoice == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Invoice')),
            body: const Center(child: Text('Invoice not found')),
          );
        }

        final isSale = invoice.invoiceType == 'sale';
        final partyAsync = ref.watch(partyByIdProvider(invoice.partyId));

        return Scaffold(
          appBar: AppBar(
            title: Text(invoice.invoiceNo),
            actions: [
              IconButton(
                icon: const Icon(Icons.picture_as_pdf),
                tooltip: 'Print PDF',
                onPressed: () async {
                  final party = partyAsync.valueOrNull;
                  final items = itemsAsync.valueOrNull;
                  if (party == null || items == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Still loading data, please wait...')),
                    );
                    return;
                  }
                  
                  final business = await ref.read(databaseProvider).getBusiness();
                  final pdfBytes = await PdfInvoiceService.generateInvoicePdf(
                    invoice: invoice,
                    items: items,
                    party: party,
                    business: business,
                  );
                  
                  await Printing.layoutPdf(
                    onLayout: (format) async => pdfBytes,
                    name: 'Invoice_${invoice.invoiceNo.replaceAll('/', '_')}.pdf',
                  );
                },
              ),
              IconButton(
                icon: const Icon(Icons.share),
                tooltip: 'Share PDF',
                onPressed: () async {
                  final party = partyAsync.valueOrNull;
                  final items = itemsAsync.valueOrNull;
                  if (party == null || items == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Still loading data, please wait...')),
                    );
                    return;
                  }
                  
                  final business = await ref.read(databaseProvider).getBusiness();
                  final pdfBytes = await PdfInvoiceService.generateInvoicePdf(
                    invoice: invoice,
                    items: items,
                    party: party,
                    business: business,
                  );
                  
                  await Printing.sharePdf(
                    bytes: pdfBytes,
                    filename: 'Invoice_${invoice.invoiceNo.replaceAll('/', '_')}.pdf',
                  );
                },
              ),
              PopupMenuButton<String>(
                onSelected: (value) async {
                  if (value == 'delete') {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Delete Invoice?'),
                        content: Text('Delete ${invoice.invoiceNo}? This cannot be undone.'),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                          FilledButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            style: FilledButton.styleFrom(backgroundColor: Colors.red),
                            child: const Text('Delete'),
                          ),
                        ],
                      ),
                    );
                    if (confirm == true) {
                      await ref.read(invoiceRepositoryProvider).deleteInvoice(invoice.id);
                      ref.invalidate(invoicesProvider);
                      if (context.mounted) context.pop();
                    }
                  }
                },
                itemBuilder: (ctx) => [
                  const PopupMenuItem(value: 'delete', child: Text('Delete Invoice')),
                ],
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // ─── Invoice Type Badge ───────────────────────────
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: (isSale ? AppColors.profit : AppColors.loss).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      isSale ? '↑ SALE' : '↓ PURCHASE',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: isSale ? AppColors.profit : AppColors.loss,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(formatDate(invoice.invoiceDate), style: theme.textTheme.bodyMedium),
                ],
              ),
              const SizedBox(height: 16),

              // ─── Party Info ───────────────────────────────────
              partyAsync.when(
                data: (party) => Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Text(party?.name.substring(0, 1) ?? '?'),
                    ),
                    title: Text(party?.name ?? 'Unknown Party'),
                    subtitle: party?.gstin != null ? Text('GSTIN: ${party!.gstin}') : null,
                    trailing: IconButton(
                      icon: const Icon(Icons.open_in_new, size: 20),
                      onPressed: () => context.push('/parties/${invoice.partyId}'),
                    ),
                  ),
                ),
                loading: () => const LinearProgressIndicator(),
                error: (_, __) => const SizedBox.shrink(),
              ),
              const SizedBox(height: 16),

              // ─── Line Items ───────────────────────────────────
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Items', style: theme.textTheme.titleMedium),
                      const Divider(),
                      itemsAsync.when(
                        data: (items) => Column(
                          children: items.map((item) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(child: Text(item.commodity, style: theme.textTheme.titleSmall)),
                                    Text('HSN: ${item.hsnCode}', style: theme.textTheme.bodySmall),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('${item.bales} Bales • ${item.quantity} ${item.unit} @ ₹${item.rate.toStringAsFixed(2)}',
                                      style: theme.textTheme.bodySmall),
                                    Text(formatCurrency(item.amount),
                                      style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                                  ],
                                ),
                              ],
                            ),
                          )).toList(),
                        ),
                        loading: () => const CircularProgressIndicator(),
                        error: (e, _) => Text('Error: $e'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // ─── GST & Total ──────────────────────────────────
              Card(
                color: theme.colorScheme.primaryContainer.withValues(alpha: 0.15),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _Row('Taxable Amount', formatCurrency(invoice.taxableAmount)),
                      if (invoice.cgstAmount > 0)
                        _Row('CGST (${invoice.cgstRate}%)', formatCurrency(invoice.cgstAmount)),
                      if (invoice.sgstAmount > 0)
                        _Row('SGST (${invoice.sgstRate}%)', formatCurrency(invoice.sgstAmount)),
                      if (invoice.igstAmount > 0)
                        _Row('IGST (${invoice.igstRate}%)', formatCurrency(invoice.igstAmount)),
                      const Divider(),
                      _Row('Total Amount', formatCurrency(invoice.totalAmount), bold: true),
                      const Divider(),
                      _Row('Amount Paid', formatCurrency(invoice.amountPaid),
                        color: AppColors.paid),
                      _Row('Balance Due',
                        formatCurrency(invoice.totalAmount - invoice.amountPaid),
                        bold: true,
                        color: invoice.totalAmount - invoice.amountPaid > 0
                            ? AppColors.pending : AppColors.paid),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // ─── Amount in Words ──────────────────────────────
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Amount in Words', style: theme.textTheme.labelMedium),
                      const SizedBox(height: 4),
                      Text(
                        amountInWords(invoice.totalAmount),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // ─── Action Buttons ───────────────────────────────
              if (invoice.paymentStatus != 'paid')
                FilledButton.icon(
                  onPressed: () => context.push(
                    '/payments/new?invoiceId=${invoice.id}&partyId=${invoice.partyId}',
                  ),
                  icon: const Icon(Icons.payments),
                  label: const Text('Record Payment'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(double.infinity, 52),
                  ),
                ),
              const SizedBox(height: 32),
            ],
          ),
        );
      },
      loading: () => Scaffold(
        appBar: AppBar(title: const Text('Invoice')),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(title: const Text('Invoice')),
        body: Center(child: Text('Error: $e')),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  final Color? color;

  const _Row(this.label, this.value, {this.bold = false, this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: bold
            ? Theme.of(context).textTheme.titleSmall
            : Theme.of(context).textTheme.bodyMedium),
          Text(value, style: (bold
            ? Theme.of(context).textTheme.titleMedium
            : Theme.of(context).textTheme.bodyMedium)?.copyWith(
              fontWeight: bold ? FontWeight.bold : null, color: color)),
        ],
      ),
    );
  }
}
