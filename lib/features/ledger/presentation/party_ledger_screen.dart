/// Party ledger screen — shows chronological statement for a party.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/theme/color_scheme.dart';
import '../../../core/database/app_database.dart';
import '../../../main.dart';
import '../../parties/data/party_repository.dart';
import '../../bills/data/invoice_repository.dart';
import '../../payments/data/payment_repository.dart';

/// Displays a chronological ledger for a specific party.
class PartyLedgerScreen extends ConsumerWidget {
  final String partyId;

  const PartyLedgerScreen({super.key, required this.partyId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final partyAsync = ref.watch(partyByIdProvider(partyId));
    final invoicesAsync = ref.watch(invoicesByPartyProvider(partyId));
    final paymentsAsync = ref.watch(paymentsByPartyProvider(partyId));
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Party Ledger'),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            tooltip: 'Download PDF',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('PDF generation coming in next update!')),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.share),
            tooltip: 'Share via WhatsApp',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('WhatsApp sharing coming in next update!')),
              );
            },
          ),
        ],
      ),
      body: partyAsync.when(
        data: (party) {
          if (party == null) return const Center(child: Text('Party not found'));

          return invoicesAsync.when(
            data: (invoices) {
              return paymentsAsync.when(
                data: (payments) {
                  // Build ledger entries
                  final entries = <_LedgerEntry>[];

                  // Opening balance
                  double runningBalance = party.openingBalance;
                  entries.add(_LedgerEntry(
                    date: party.createdAt,
                    description: 'Opening Balance',
                    debit: party.openingBalance > 0 ? party.openingBalance : 0,
                    credit: party.openingBalance < 0 ? party.openingBalance.abs() : 0,
                    balance: runningBalance,
                  ));

                  // Combine invoices and payments, sorted by date
                  final allEvents = <_LedgerEvent>[];
                  for (final inv in invoices) {
                    allEvents.add(_LedgerEvent(
                      date: inv.invoiceDate,
                      type: inv.invoiceType == 'sale' ? 'sale' : 'purchase',
                      description: '${inv.invoiceType == "sale" ? "Sale" : "Purchase"} - ${inv.invoiceNo}',
                      amount: inv.totalAmount,
                    ));
                  }
                  for (final pay in payments) {
                    allEvents.add(_LedgerEvent(
                      date: pay.paymentDate,
                      type: 'payment',
                      description: 'Payment - ${pay.paymentMode.toUpperCase()}'
                          '${pay.referenceNo != null ? " (${pay.referenceNo})" : ""}',
                      amount: pay.amount,
                    ));
                  }

                  allEvents.sort((a, b) => a.date.compareTo(b.date));

                  for (final event in allEvents) {
                    double debit = 0;
                    double credit = 0;

                    if (event.type == 'sale') {
                      debit = event.amount; // Party owes us
                      runningBalance += event.amount;
                    } else if (event.type == 'purchase') {
                      credit = event.amount; // We owe party
                      runningBalance -= event.amount;
                    } else if (event.type == 'payment') {
                      credit = event.amount; // Payment received/made
                      runningBalance -= event.amount;
                    }

                    entries.add(_LedgerEntry(
                      date: event.date,
                      description: event.description,
                      debit: debit,
                      credit: credit,
                      balance: runningBalance,
                    ));
                  }

                  return Column(
                    children: [
                      // Party header
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        color: theme.colorScheme.primaryContainer.withValues(alpha: 0.2),
                        child: Column(
                          children: [
                            Text(party.name, style: theme.textTheme.titleLarge),
                            if (party.gstin != null)
                              Text('GSTIN: ${party.gstin}', style: theme.textTheme.bodySmall),
                            const SizedBox(height: 8),
                            Text(
                              'Closing Balance: ${formatCurrency(runningBalance)}',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: runningBalance >= 0 ? AppColors.profit : AppColors.loss,
                              ),
                            ),
                            Text(
                              runningBalance >= 0 ? 'Receivable' : 'Payable',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: runningBalance >= 0 ? AppColors.profit : AppColors.loss,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Ledger table
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: DataTable(
                            columnSpacing: 16,
                            columns: const [
                              DataColumn(label: Text('Date')),
                              DataColumn(label: Text('Description')),
                              DataColumn(label: Text('Debit'), numeric: true),
                              DataColumn(label: Text('Credit'), numeric: true),
                              DataColumn(label: Text('Balance'), numeric: true),
                            ],
                            rows: entries.map((e) => DataRow(
                              cells: [
                                DataCell(Text(formatDateShort(e.date),
                                  style: theme.textTheme.bodySmall)),
                                DataCell(SizedBox(
                                  width: 160,
                                  child: Text(e.description,
                                    style: theme.textTheme.bodySmall, maxLines: 2),
                                )),
                                DataCell(Text(
                                  e.debit > 0 ? formatCurrencyNoDecimal(e.debit) : '',
                                  style: theme.textTheme.bodySmall?.copyWith(color: AppColors.profit),
                                )),
                                DataCell(Text(
                                  e.credit > 0 ? formatCurrencyNoDecimal(e.credit) : '',
                                  style: theme.textTheme.bodySmall?.copyWith(color: AppColors.loss),
                                )),
                                DataCell(Text(
                                  formatCurrencyNoDecimal(e.balance),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: e.balance >= 0 ? AppColors.profit : AppColors.loss,
                                  ),
                                )),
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
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Error: $e')),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}

class _LedgerEntry {
  final DateTime date;
  final String description;
  final double debit;
  final double credit;
  final double balance;

  const _LedgerEntry({
    required this.date,
    required this.description,
    required this.debit,
    required this.credit,
    required this.balance,
  });
}

class _LedgerEvent {
  final DateTime date;
  final String type;
  final String description;
  final double amount;

  const _LedgerEvent({
    required this.date,
    required this.type,
    required this.description,
    required this.amount,
  });
}
