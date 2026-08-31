/// Bill form screen — create a new Sale or Purchase invoice.
///
/// The heart of the app: party selection, commodity picker,
/// cotton calculator (candy→quintal), GST calculation, and save.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/cotton_constants.dart';
import '../../../core/constants/gst_constants.dart';
import '../../../core/utils/cotton_calculator.dart';
import '../../../core/utils/gst_calculator.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/theme/color_scheme.dart';
import '../../../core/database/app_database.dart';
import '../../../main.dart';
import '../../parties/data/party_repository.dart';
import '../data/invoice_repository.dart';

/// Screen to create a new Sale or Purchase bill.
class BillFormScreen extends ConsumerStatefulWidget {
  final String invoiceType;
  final String? editInvoiceId;

  const BillFormScreen({
    super.key,
    required this.invoiceType,
    this.editInvoiceId,
  });

  @override
  ConsumerState<BillFormScreen> createState() => _BillFormScreenState();
}

class _BillFormScreenState extends ConsumerState<BillFormScreen> {
  final _formKey = GlobalKey<FormState>();

  // Invoice fields
  String _invoiceNo = '';
  DateTime _invoiceDate = DateTime.now();
  Party? _selectedParty;
  String? _notes;

  // Commodity fields
  CottonCommodity? _selectedCommodity;
  final _balesController = TextEditingController();
  final _quantityController = TextEditingController();
  final _candyRateController = TextEditingController();
  final _quintalRateController = TextEditingController();

  // GST
  double _gstRate = kDefaultCottonGstRate;
  bool _useCandyRate = true;

  // Calculated values
  double _taxableAmount = 0;
  GstCalculation? _gstCalc;
  bool _isLoading = false;

  // Business state code for GST type detection
  String? _businessStateCode;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    final db = ref.read(databaseProvider);

    // Get next invoice number
    final nextNo = await db.getNextInvoiceNumber(widget.invoiceType);
    
    // Get business state code
    final business = await db.getBusiness();

    if (mounted) {
      setState(() {
        _invoiceNo = nextNo;
        _businessStateCode = business?.stateCode;
        _selectedCommodity = kCottonCommodities.first;
        _gstRate = _selectedCommodity?.defaultGstRate ?? kDefaultCottonGstRate;
      });
    }
  }

  @override
  void dispose() {
    _balesController.dispose();
    _quantityController.dispose();
    _candyRateController.dispose();
    _quintalRateController.dispose();
    super.dispose();
  }

  void _recalculate() {
    final bales = int.tryParse(_balesController.text) ?? 0;
    final candyRate = double.tryParse(_candyRateController.text) ?? 0;
    final quintalRate = double.tryParse(_quintalRateController.text) ?? 0;
    final manualQty = double.tryParse(_quantityController.text);

    // Cotton calculation
    final cotton = calculateCotton(
      candyRate: _useCandyRate ? candyRate : null,
      quintalRate: !_useCandyRate ? quintalRate : null,
      bales: bales,
      manualQuantityQtl: manualQty,
    );

    // Update rate fields
    if (_useCandyRate && candyRate > 0) {
      _quintalRateController.text = cotton.quintalRate.toStringAsFixed(2);
    } else if (!_useCandyRate && quintalRate > 0) {
      _candyRateController.text = cotton.candyRate.toStringAsFixed(2);
    }

    // GST calculation
    final gstCalc = calculateGst(
      taxableAmount: cotton.grossAmount,
      gstRate: _gstRate,
      businessStateCode: _businessStateCode,
      partyStateCode: _selectedParty?.stateCode,
    );

    setState(() {
      _taxableAmount = cotton.grossAmount;
      _gstCalc = gstCalc;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isSale = widget.invoiceType == 'sale';
    final partiesAsync = ref.watch(partiesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(isSale ? 'New Sale Invoice' : 'New Purchase Invoice'),
        backgroundColor: isSale
            ? AppColors.profit.withValues(alpha: 0.05)
            : AppColors.loss.withValues(alpha: 0.05),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ─── Invoice Header ─────────────────────────────────
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Invoice Details', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 12),

                    // Invoice number (auto-generated)
                    TextFormField(
                      initialValue: _invoiceNo,
                      decoration: const InputDecoration(
                        labelText: 'Invoice No.',
                        prefixIcon: Icon(Icons.tag),
                      ),
                      readOnly: true,
                    ),
                    const SizedBox(height: 12),

                    // Date picker
                    InkWell(
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: _invoiceDate,
                          firstDate: DateTime(2020),
                          lastDate: DateTime.now().add(const Duration(days: 365)),
                        );
                        if (date != null) {
                          setState(() => _invoiceDate = date);
                        }
                      },
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Invoice Date',
                          prefixIcon: Icon(Icons.calendar_today),
                        ),
                        child: Text(
                          '${_invoiceDate.day}/${_invoiceDate.month}/${_invoiceDate.year}',
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Party selector
                    partiesAsync.when(
                      data: (parties) => DropdownButtonFormField<Party>(
                        value: _selectedParty,
                        decoration: InputDecoration(
                          labelText: isSale ? 'Buyer *' : 'Supplier *',
                          prefixIcon: const Icon(Icons.person),
                        ),
                        items: parties.map((p) {
                          return DropdownMenuItem(
                            value: p,
                            child: Text(p.name),
                          );
                        }).toList(),
                        onChanged: (party) {
                          setState(() => _selectedParty = party);
                          _recalculate();
                        },
                        validator: (v) => v == null ? 'Select a party' : null,
                      ),
                      loading: () => const LinearProgressIndicator(),
                      error: (e, _) => Text('Error: $e'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // ─── Commodity Selection ────────────────────────────
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Commodity', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 12),

                    DropdownButtonFormField<CottonCommodity>(
                      value: _selectedCommodity,
                      decoration: const InputDecoration(
                        labelText: 'Cotton Commodity',
                        prefixIcon: Icon(Icons.category),
                      ),
                      items: kCottonCommodities.map((c) {
                        return DropdownMenuItem(
                          value: c,
                          child: Text(c.name),
                        );
                      }).toList(),
                      onChanged: (commodity) {
                        setState(() {
                          _selectedCommodity = commodity;
                          _gstRate = commodity?.defaultGstRate ?? kDefaultCottonGstRate;
                        });
                        _recalculate();
                      },
                    ),

                    if (_selectedCommodity != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Row(
                          children: [
                            Chip(
                              label: Text('HSN: ${_selectedCommodity!.hsnCode}'),
                              avatar: const Icon(Icons.numbers, size: 16),
                            ),
                            const SizedBox(width: 8),
                            Chip(
                              label: Text('GST: ${_gstRate.toStringAsFixed(1)}%'),
                              avatar: const Icon(Icons.percent, size: 16),
                            ),
                            const SizedBox(width: 8),
                            Chip(
                              label: Text(_selectedCommodity!.unit),
                              avatar: const Icon(Icons.straighten, size: 16),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // ─── Cotton Calculator ──────────────────────────────
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Cotton Calculator', style: theme.textTheme.titleMedium),
                        SegmentedButton<bool>(
                          segments: const [
                            ButtonSegment(value: true, label: Text('Candy')),
                            ButtonSegment(value: false, label: Text('Quintal')),
                          ],
                          selected: {_useCandyRate},
                          onSelectionChanged: (v) {
                            setState(() => _useCandyRate = v.first);
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Candy Rate
                    if (_useCandyRate)
                      TextFormField(
                        controller: _candyRateController,
                        decoration: const InputDecoration(
                          labelText: 'Candy Rate (₹)',
                          prefixIcon: Icon(Icons.currency_rupee),
                          helperText: 'Rate × 0.2812 = Quintal Rate',
                        ),
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        onChanged: (_) => _recalculate(),
                      ),

                    // Quintal Rate
                    if (!_useCandyRate)
                      TextFormField(
                        controller: _quintalRateController,
                        decoration: const InputDecoration(
                          labelText: 'Quintal Rate (₹)',
                          prefixIcon: Icon(Icons.currency_rupee),
                        ),
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        onChanged: (_) => _recalculate(),
                      ),
                    const SizedBox(height: 12),

                    // Derived rate display
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primaryContainer.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _useCandyRate ? 'Quintal Rate:' : 'Candy Rate:',
                            style: theme.textTheme.bodyMedium,
                          ),
                          Text(
                            _useCandyRate
                                ? '₹${_quintalRateController.text.isEmpty ? "0.00" : _quintalRateController.text}'
                                : '₹${_candyRateController.text.isEmpty ? "0.00" : _candyRateController.text}',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Bales & Quantity
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _balesController,
                            decoration: const InputDecoration(
                              labelText: 'Bales',
                              prefixIcon: Icon(Icons.inventory_2),
                            ),
                            keyboardType: TextInputType.number,
                            onChanged: (value) {
                              // Auto-calculate quintals from bales
                              final bales = int.tryParse(value) ?? 0;
                              final qtl = balesToQuintals(bales);
                              _quantityController.text = qtl.toStringAsFixed(1);
                              _recalculate();
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _quantityController,
                            decoration: InputDecoration(
                              labelText: 'Quantity (${_selectedCommodity?.unit ?? "Qtl"})',
                              prefixIcon: const Icon(Icons.scale),
                            ),
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            onChanged: (_) => _recalculate(),
                            validator: (v) {
                              final val = double.tryParse(v ?? '');
                              if (val == null || val <= 0) return 'Enter quantity';
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // ─── GST Section ────────────────────────────────────
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('GST Calculation', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 12),

                    // GST Rate selector
                    DropdownButtonFormField<double>(
                      value: _gstRate,
                      decoration: const InputDecoration(
                        labelText: 'GST Rate',
                        prefixIcon: Icon(Icons.percent),
                      ),
                      items: kGstRates.map((rate) {
                        return DropdownMenuItem(
                          value: rate,
                          child: Text(rate == 0 ? 'Exempt (0%)' : '${rate.toStringAsFixed(1)}%'),
                        );
                      }).toList(),
                      onChanged: (rate) {
                        setState(() => _gstRate = rate ?? kDefaultCottonGstRate);
                        _recalculate();
                      },
                    ),
                    const SizedBox(height: 12),

                    // GST Type indicator
                    if (_gstCalc != null)
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.tertiaryContainer.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.info_outline, size: 16,
                              color: theme.colorScheme.tertiary),
                            const SizedBox(width: 8),
                            Text(
                              switch (_gstCalc!.gstType) {
                                GstType.intraState => 'Intra-State: CGST + SGST',
                                GstType.interState => 'Inter-State: IGST',
                                GstType.exempt => 'GST Exempt',
                              },
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: theme.colorScheme.tertiary,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // ─── Invoice Summary ────────────────────────────────
            Card(
              color: theme.colorScheme.primaryContainer.withValues(alpha: 0.15),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Invoice Summary', style: theme.textTheme.titleMedium),
                    const Divider(),
                    _SummaryRow(
                      label: 'Taxable Amount',
                      value: formatCurrency(_taxableAmount),
                    ),
                    if (_gstCalc != null) ...[
                      if (_gstCalc!.gstType == GstType.intraState) ...[
                        _SummaryRow(
                          label: 'CGST (${_gstCalc!.cgstRate}%)',
                          value: formatCurrency(_gstCalc!.cgstAmount),
                        ),
                        _SummaryRow(
                          label: 'SGST (${_gstCalc!.sgstRate}%)',
                          value: formatCurrency(_gstCalc!.sgstAmount),
                        ),
                      ],
                      if (_gstCalc!.gstType == GstType.interState)
                        _SummaryRow(
                          label: 'IGST (${_gstCalc!.igstRate}%)',
                          value: formatCurrency(_gstCalc!.igstAmount),
                        ),
                      const Divider(),
                      _SummaryRow(
                        label: 'Total Amount',
                        value: formatCurrency(_gstCalc!.totalAmount),
                        isBold: true,
                        valueColor: isSale ? AppColors.profit : AppColors.loss,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // ─── Notes ──────────────────────────────────────────
            TextFormField(
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                prefixIcon: Icon(Icons.note),
              ),
              maxLines: 2,
              onChanged: (v) => _notes = v,
            ),
            const SizedBox(height: 24),

            // ─── Save Button ────────────────────────────────────
            FilledButton.icon(
              onPressed: _isLoading ? null : _saveBill,
              icon: _isLoading
                  ? const SizedBox(
                      width: 20, height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save),
              label: Text(isSale ? 'Save Sale Invoice' : 'Save Purchase Invoice'),
              style: FilledButton.styleFrom(
                minimumSize: const Size(double.infinity, 52),
                backgroundColor: isSale ? AppColors.profit : AppColors.loss,
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Future<void> _saveBill() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedParty == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a party')),
      );
      return;
    }
    if (_gstCalc == null || _taxableAmount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter quantity and rate')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final invoiceId = const Uuid().v4();
      final repo = ref.read(invoiceRepositoryProvider);

      await repo.createInvoice(
        id: invoiceId,
        invoiceNo: _invoiceNo,
        invoiceType: widget.invoiceType,
        invoiceDate: _invoiceDate,
        partyId: _selectedParty!.id,
        taxableAmount: _taxableAmount,
        cgstRate: _gstCalc!.cgstRate,
        cgstAmount: _gstCalc!.cgstAmount,
        sgstRate: _gstCalc!.sgstRate,
        sgstAmount: _gstCalc!.sgstAmount,
        igstRate: _gstCalc!.igstRate,
        igstAmount: _gstCalc!.igstAmount,
        totalAmount: _gstCalc!.totalAmount,
        notes: _notes,
        items: [
          InvoiceItemData(
            id: const Uuid().v4(),
            commodity: _selectedCommodity?.name ?? 'Raw Cotton',
            hsnCode: _selectedCommodity?.hsnCode ?? '5201',
            bales: int.tryParse(_balesController.text) ?? 0,
            quantity: double.tryParse(_quantityController.text) ?? 0,
            unit: _selectedCommodity?.unit ?? 'Qtl',
            rate: double.tryParse(_quintalRateController.text) ?? 0,
            amount: _taxableAmount,
            candyRate: double.tryParse(_candyRateController.text),
          ),
        ],
      );

      ref.invalidate(invoicesProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Invoice $_invoiceNo saved!'),
            behavior: SnackBarBehavior.floating,
          ),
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

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isBold;
  final Color? valueColor;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.isBold = false,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: isBold
                ? Theme.of(context).textTheme.titleSmall
                : Theme.of(context).textTheme.bodyMedium,
          ),
          Text(
            value,
            style: (isBold
                    ? Theme.of(context).textTheme.titleMedium
                    : Theme.of(context).textTheme.bodyMedium)
                ?.copyWith(
              fontWeight: isBold ? FontWeight.bold : null,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}
