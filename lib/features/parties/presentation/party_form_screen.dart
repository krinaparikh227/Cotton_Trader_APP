/// Party form screen — create or edit a party.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/gst_constants.dart';
import '../data/party_repository.dart';

/// Screen to create a new party or edit an existing one.
class PartyFormScreen extends ConsumerStatefulWidget {
  final String? editPartyId;

  const PartyFormScreen({super.key, this.editPartyId});

  @override
  ConsumerState<PartyFormScreen> createState() => _PartyFormScreenState();
}

class _PartyFormScreenState extends ConsumerState<PartyFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _gstinController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _openingBalanceController = TextEditingController(text: '0');

  String _partyType = 'both';
  String? _stateCode;
  bool _isLoading = false;
  bool _isEdit = false;

  @override
  void initState() {
    super.initState();
    if (widget.editPartyId != null) {
      _isEdit = true;
      _loadParty();
    }
  }

  Future<void> _loadParty() async {
    final party = await ref.read(partyByIdProvider(widget.editPartyId!).future);
    if (party != null && mounted) {
      setState(() {
        _nameController.text = party.name;
        _gstinController.text = party.gstin ?? '';
        _phoneController.text = party.phone ?? '';
        _emailController.text = party.email ?? '';
        _addressController.text = party.address ?? '';
        _cityController.text = party.city ?? '';
        _openingBalanceController.text = party.openingBalance.toString();
        _partyType = party.partyType;
        _stateCode = party.stateCode;
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _gstinController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _openingBalanceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Party' : 'New Party'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ─── Party Name ─────────────────────────────────────
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Party / Mill Name *',
                prefixIcon: Icon(Icons.business),
              ),
              textCapitalization: TextCapitalization.words,
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Name is required' : null,
            ),
            const SizedBox(height: 16),

            // ─── GSTIN ──────────────────────────────────────────
            TextFormField(
              controller: _gstinController,
              decoration: const InputDecoration(
                labelText: 'GSTIN',
                prefixIcon: Icon(Icons.badge),
                hintText: '22AAAAA0000A1Z5',
              ),
              textCapitalization: TextCapitalization.characters,
              maxLength: 15,
              onChanged: (value) {
                // Auto-detect state code from GSTIN
                if (value.length >= 2) {
                  final code = extractStateCode(value);
                  if (code != null) {
                    setState(() => _stateCode = code);
                  }
                }
              },
              validator: (v) {
                if (v != null && v.isNotEmpty && v.length != 15) {
                  return 'GSTIN must be 15 characters';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // ─── Phone ──────────────────────────────────────────
            TextFormField(
              controller: _phoneController,
              decoration: const InputDecoration(
                labelText: 'Phone / WhatsApp',
                prefixIcon: Icon(Icons.phone),
                hintText: '9876543210',
              ),
              keyboardType: TextInputType.phone,
              maxLength: 10,
            ),
            const SizedBox(height: 16),

            // ─── Email ──────────────────────────────────────────
            TextFormField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.email),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 16),

            // ─── Party Type ─────────────────────────────────────
            Text('Party Type', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: PartyType.values.map((type) {
                return ButtonSegment<String>(
                  value: type.name,
                  label: Text(type.label),
                );
              }).toList(),
              selected: {_partyType},
              onSelectionChanged: (selected) {
                setState(() => _partyType = selected.first);
              },
            ),
            const SizedBox(height: 16),

            // ─── State ──────────────────────────────────────────
            DropdownButtonFormField<String>(
              initialValue: _stateCode,
              decoration: const InputDecoration(
                labelText: 'State',
                prefixIcon: Icon(Icons.location_on),
              ),
              items: kStateCodes.entries.map((e) {
                return DropdownMenuItem(
                  value: e.key,
                  child: Text('${e.key} - ${e.value}'),
                );
              }).toList(),
              onChanged: (v) => setState(() => _stateCode = v),
            ),
            const SizedBox(height: 16),

            // ─── Address ────────────────────────────────────────
            TextFormField(
              controller: _addressController,
              decoration: const InputDecoration(
                labelText: 'Address',
                prefixIcon: Icon(Icons.location_city),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 16),

            // ─── City ───────────────────────────────────────────
            TextFormField(
              controller: _cityController,
              decoration: const InputDecoration(
                labelText: 'City',
                prefixIcon: Icon(Icons.map),
              ),
            ),
            const SizedBox(height: 16),

            // ─── Opening Balance ────────────────────────────────
            TextFormField(
              controller: _openingBalanceController,
              decoration: const InputDecoration(
                labelText: 'Opening Balance (₹)',
                prefixIcon: Icon(Icons.account_balance_wallet),
                helperText: 'Positive = Receivable, Negative = Payable',
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
            ),
            const SizedBox(height: 32),

            // ─── Save Button ────────────────────────────────────
            FilledButton.icon(
              onPressed: _isLoading ? null : _saveParty,
              icon: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save),
              label: Text(_isEdit ? 'Update Party' : 'Save Party'),
              style: FilledButton.styleFrom(
                minimumSize: const Size(double.infinity, 52),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Future<void> _saveParty() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final repo = ref.read(partyRepositoryProvider);
      final balance = double.tryParse(_openingBalanceController.text) ?? 0;

      if (_isEdit) {
        await repo.updateParty(
          id: widget.editPartyId!,
          name: _nameController.text.trim(),
          gstin: _gstinController.text.trim().isNotEmpty ? _gstinController.text.trim() : null,
          phone: _phoneController.text.trim().isNotEmpty ? _phoneController.text.trim() : null,
          email: _emailController.text.trim().isNotEmpty ? _emailController.text.trim() : null,
          partyType: _partyType,
          address: _addressController.text.trim().isNotEmpty ? _addressController.text.trim() : null,
          stateCode: _stateCode,
          city: _cityController.text.trim().isNotEmpty ? _cityController.text.trim() : null,
          openingBalance: balance,
        );
      } else {
        await repo.createParty(
          id: const Uuid().v4(),
          name: _nameController.text.trim(),
          gstin: _gstinController.text.trim().isNotEmpty ? _gstinController.text.trim() : null,
          phone: _phoneController.text.trim().isNotEmpty ? _phoneController.text.trim() : null,
          email: _emailController.text.trim().isNotEmpty ? _emailController.text.trim() : null,
          partyType: _partyType,
          address: _addressController.text.trim().isNotEmpty ? _addressController.text.trim() : null,
          stateCode: _stateCode,
          city: _cityController.text.trim().isNotEmpty ? _cityController.text.trim() : null,
          openingBalance: balance,
        );
      }

      ref.invalidate(partiesProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isEdit ? 'Party updated!' : 'Party saved!'),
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
