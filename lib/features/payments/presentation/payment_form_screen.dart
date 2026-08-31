/// Payment form screen — record a payment against an invoice.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/database/app_database.dart';
import '../../../main.dart';
import '../../bills/data/invoice_repository.dart';
import '../../parties/data/party_repository.dart';
import '../data/payment_repository.dart';

/// Screen to record a payment against an invoice.
class PaymentFormScreen extends ConsumerStatefulWidget {
  final String? invoiceId;
  final String? partyId;

  const PaymentFormScreen({super.key, this.invoiceId, this.partyId});

  @override
  ConsumerState<PaymentFormScreen> createState() => _PaymentFormScreenState();
}

class _PaymentFormScreenState extends ConsumerState<PaymentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _referenceController = TextEditingController();
  final _notesController = TextEditingController();

  DateTime _paymentDate = DateTime.now();
  String _paymentMode = 'cash';
  
  Party? _selectedParty;
  Invoice? _selectedInvoice;
  List<Invoice> _partyInvoices = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    final db = ref.read(databaseProvider);

    if (widget.invoiceId != null) {
      final invoice = await db.getInvoiceById(widget.invoiceId!);
      if (invoice != null) {
        final party = await db.getPartyById(invoice.partyId);
        setState(() {
          _selectedInvoice = invoice;
          _selectedParty = party;
          _amountController.text = (invoice.totalAmount - invoice.amountPaid).toStringAsFixed(2);
        });
      }
    }

    if (widget.partyId != null && _selectedParty == null) {
      final party = await db.getPartyById(widget.partyId!);
      if (party != null) {
        setState(() => _selectedParty = party);
        _loadPartyInvoices(party.id);
      }
    }
  }

  Future<void> _loadPartyInvoices(String partyId) async {
    final db = ref.read(databaseProvider);
    final invoices = await db.getInvoicesByParty(partyId);
    setState(() {
      _partyInvoices = invoices.where((i) => i.paymentStatus != 'paid').toList();
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    _referenceController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final partiesAsync = ref.watch(partiesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Record Payment')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ─── Party Selector ─────────────────────────────────
            partiesAsync.when(
              data: (parties) => DropdownButtonFormField<Party>(
                initialValue: _selectedParty,
                decoration: const InputDecoration(
                  labelText: 'Party *',
                  prefixIcon: Icon(Icons.person),
                ),
                items: parties.map((p) => DropdownMenuItem(
                  value: p,
                  child: Text(p.name),
                )).toList(),
                onChanged: (party) {
                  setState(() {
                    _selectedParty = party;
                    _selectedInvoice = null;
                  });
                  if (party != null) _loadPartyInvoices(party.id);
                },
                validator: (v) => v == null ? 'Select a party' : null,
              ),
              loading: () => const LinearProgressIndicator(),
              error: (e, _) => Text('Error: $e'),
            ),
            const SizedBox(height: 16),

            // ─── Invoice Selector ───────────────────────────────
            if (_partyInvoices.isNotEmpty)
              DropdownButtonFormField<Invoice>(
                initialValue: _selectedInvoice,
                decoration: const InputDecoration(
                  labelText: 'Against Invoice *',
                  prefixIcon: Icon(Icons.receipt),
                ),
                items: _partyInvoices.map((inv) => DropdownMenuItem(
                  value: inv,
                  child: Text(
                    '${inv.invoiceNo} — ${formatCurrencyNoDecimal(inv.totalAmount)} '
                    '(Due: ${formatCurrencyNoDecimal(inv.totalAmount - inv.amountPaid)})',
                  ),
                )).toList(),
                onChanged: (inv) {
                  setState(() {
                    _selectedInvoice = inv;
                    if (inv != null) {
                      _amountController.text = (inv.totalAmount - inv.amountPaid).toStringAsFixed(2);
                    }
                  });
                },
                validator: (v) => v == null ? 'Select an invoice' : null,
              ),
            const SizedBox(height: 16),

            // ─── Amount ─────────────────────────────────────────
            TextFormField(
              controller: _amountController,
              decoration: InputDecoration(
                labelText: 'Amount (₹) *',
                prefixIcon: const Icon(Icons.currency_rupee),
                helperText: _selectedInvoice != null
                    ? 'Balance: ${formatCurrency(_selectedInvoice!.totalAmount - _selectedInvoice!.amountPaid)}'
                    : null,
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              validator: (v) {
                final amount = double.tryParse(v ?? '');
                if (amount == null || amount <= 0) return 'Enter valid amount';
                return null;
              },
            ),
            const SizedBox(height: 16),

            // ─── Payment Mode ───────────────────────────────────
            Text('Payment Mode', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: PaymentMode.values.map((mode) {
                final isSelected = _paymentMode == mode.name;
                return ChoiceChip(
                  label: Text(mode.label),
                  selected: isSelected,
                  onSelected: (_) => setState(() => _paymentMode = mode.name),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            // ─── Reference ──────────────────────────────────────
            TextFormField(
              controller: _referenceController,
              decoration: const InputDecoration(
                labelText: 'Reference No. (UTR/Cheque)',
                prefixIcon: Icon(Icons.numbers),
              ),
            ),
            const SizedBox(height: 16),

            // ─── Date ───────────────────────────────────────────
            InkWell(
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _paymentDate,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                );
                if (date != null) setState(() => _paymentDate = date);
              },
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Payment Date',
                  prefixIcon: Icon(Icons.calendar_today),
                ),
                child: Text('${_paymentDate.day}/${_paymentDate.month}/${_paymentDate.year}'),
              ),
            ),
            const SizedBox(height: 16),

            // ─── Notes ──────────────────────────────────────────
            TextFormField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                prefixIcon: Icon(Icons.note),
              ),
            ),
            const SizedBox(height: 24),

            // ─── Save ───────────────────────────────────────────
            FilledButton.icon(
              onPressed: _isLoading ? null : _savePayment,
              icon: _isLoading
                  ? const SizedBox(width: 20, height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.payments),
              label: const Text('Record Payment'),
              style: FilledButton.styleFrom(
                minimumSize: const Size(double.infinity, 52),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _savePayment() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final repo = ref.read(paymentRepositoryProvider);
      await repo.recordPayment(
        id: const Uuid().v4(),
        invoiceId: _selectedInvoice!.id,
        partyId: _selectedParty!.id,
        amount: double.parse(_amountController.text),
        paymentDate: _paymentDate,
        paymentMode: _paymentMode,
        referenceNo: _referenceController.text.isNotEmpty ? _referenceController.text : null,
        notes: _notesController.text.isNotEmpty ? _notesController.text : null,
      );

      ref.invalidate(invoicesProvider);
      ref.invalidate(paymentsProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Payment recorded!'), behavior: SnackBarBehavior.floating),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}
